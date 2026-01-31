import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../screens/news_details_from_id_screen.dart';
import '../screens/book_details_from_id_screen.dart';
import '../screens/research_details_from_id_screen.dart';
import '../providers/notification_provider.dart';

/// Service class to handle Firebase Cloud Messaging (FCM) and local notifications
class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Global navigator key for navigation from notification tap
  static GlobalKey<NavigatorState>? navigatorKey;

  /// Notification provider for storing notifications
  static NotificationProvider? notificationProvider;

  /// Initialize the notification service
  /// Call this once during app startup
  static Future<void> initialize({GlobalKey<NavigatorState>? navKey}) async {
    navigatorKey = navKey;

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Setup message handlers
    _setupMessageHandlers();
  }

  /// Initialize flutter_local_notifications for foreground notifications
  static Future<void> _initializeLocalNotifications() async {
    // Android initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combined initialization settings
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize with tap handler
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _handleNotificationTap,
    );

    // Create Android notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'rawafid_notifications', // Must match AndroidManifest.xml
      'Rawafid Notifications',
      description: 'Notifications from Rawafid organization',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Setup FCM message handlers for different app states
  static void _setupMessageHandlers() {
    // Handle foreground messages (when app is open)
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundNotificationTap);

    // Handle notification tap when app was terminated
    _checkInitialMessage();
  }

  /// Request notification permissions from user
  static Future<bool> requestPermission() async {
    try {
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      print('Error requesting notification permission: $e');
      return false;
    }
  }

  /// Get the FCM device token
  static Future<String?> getFcmToken() async {
    try {
      String? token = await _fcm.getToken();
      print('FCM Token: $token');
      return token;
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  /// Listen for token refresh
  static void listenToTokenRefresh(Function(String) onTokenRefresh) {
    _fcm.onTokenRefresh.listen((newToken) {
      print('FCM Token refreshed: $newToken');
      onTokenRefresh(newToken);
    });
  }

  /// Handle foreground messages (when app is open)
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Foreground message received: ${message.notification?.title}');

    RemoteNotification? notification = message.notification;

    // Save notification to provider
    if (notification != null && notificationProvider != null) {
      String type = message.data['type']?.toString() ?? 'news';
      String? contentId = _extractIdFromData(message.data, type);

      print('Saving notification - Type: $type, ContentID: $contentId');

      await notificationProvider!.addNotification(
        title: notification.title ?? 'إشعار جديد',
        body: notification.body ?? '',
        type: type,
        contentId: contentId,
        imageUrl: notification.android?.imageUrl ?? notification.apple?.imageUrl,
      );
    }

    // Show local notification when app is in foreground
    if (notification != null) {
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'rawafid_notifications',
            'Rawafid Notifications',
            channelDescription: 'Notifications from Rawafid organization',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data), // Pass data as payload
      );
    }
  }

  /// Handle notification tap from local notification
  static void _handleNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      try {
        Map<String, dynamic> data = jsonDecode(response.payload!);
        _navigateToScreen(data);
      } catch (e) {
        print('Error parsing notification payload: $e');
      }
    }
  }

  /// Handle notification tap when app is in background
  static void _handleBackgroundNotificationTap(RemoteMessage message) {
    print('Background notification tapped: ${message.notification?.title}');

    // Save notification to provider
    if (message.notification != null && notificationProvider != null) {
      String type = message.data['type']?.toString() ?? 'news';
      String? contentId = _extractIdFromData(message.data, type);

      print('Saving background notification - Type: $type, ContentID: $contentId');

      notificationProvider!.addNotification(
        title: message.notification!.title ?? 'إشعار جديد',
        body: message.notification!.body ?? '',
        type: type,
        contentId: contentId,
        imageUrl: message.notification!.android?.imageUrl ?? message.notification!.apple?.imageUrl,
      );
    }

    _navigateToScreen(message.data);
  }

  /// Check if app was opened from a terminated state via notification
  static Future<void> _checkInitialMessage() async {
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();

    if (initialMessage != null) {
      print('App opened from terminated state via notification');

      // Wait for the widget tree to be built before navigating
      // This ensures navigatorKey.currentContext is available
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Add a small delay to ensure MaterialApp is fully mounted
        Future.delayed(const Duration(milliseconds: 500), () {
          _navigateToScreen(initialMessage.data);
        });
      });
    }
  }

  /// Extract ID from notification data, trying multiple possible field names
  /// for backwards compatibility with different backend formats
  static String? _extractIdFromData(Map<String, dynamic> data, String? type) {
    print(data.toString());
    // Try multiple field names in order of preference
    // This handles: id, news_id, book_id, research_id, newsId, bookId, researchId
    final possibleFields = [
      'id',              // Standard format (new backend)
      'news_id',         // Old news format
      'book_id',         // Possible book format
      'research_id',     // Possible research format
      'newsId',          // camelCase variant
      'bookId',          // camelCase variant
      'researchId',      // camelCase variant
      '${type}_id',      // Dynamic: news_id, book_id, etc.
      '${type}Id',       // Dynamic camelCase: newsId, bookId, etc.
    ];

    for (final field in possibleFields) {
      final value = data[field];
      if (value != null) {
        print('ID extracted from field "$field": $value');
        return value.toString();
      }
    }

    return null;
  }

  /// Navigate to appropriate screen based on notification data
  static void _navigateToScreen(Map<String, dynamic> data) {
    if (navigatorKey?.currentContext == null) {
      print('Navigator context is null, cannot navigate');
      return;
    }

    String? type = data['type'];
    String? id = _extractIdFromData(data, type);

    print('Notification data received - Type: $type, ID: $id');
    print('Full notification data: $data');

    if (id == null || type == null) {
      print('Missing required notification data - type: $type, id: $id');
      print('Available data keys: ${data.keys.toList()}');
      return;
    }

    switch (type) {
      case 'news':
        // Navigate to news detail screen
        Navigator.push(
          navigatorKey!.currentContext!,
          MaterialPageRoute(
            builder: (context) => NewsDetailsFromIdScreen(
              newsId: id,
            ),
          ),
        );
        break;

      case 'book':
        // Navigate to book detail screen
        print('Book notification received - ID: $id, navigating to BookDetailScreen');
        Navigator.push(
          navigatorKey!.currentContext!,
          MaterialPageRoute(
            builder: (context) => BookDetailsFromIdScreen(
              bookId: id,
            ),
          ),
        );
        break;

      case 'research':
        // Navigate to research detail screen
        print('Research notification received - ID: $id, navigating to ResearchDetailScreen');
        Navigator.push(
          navigatorKey!.currentContext!,
          MaterialPageRoute(
            builder: (context) => ResearchDetailsFromIdScreen(
              researchId: id,
            ),
          ),
        );
        break;

      default:
        print('Unknown notification type: $type');
    }
  }
}
