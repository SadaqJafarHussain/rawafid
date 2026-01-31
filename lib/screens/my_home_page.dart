import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/services/notification_service.dart';

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  /// Initialize notifications: request permission, get FCM token, send to backend
  Future<void> _initializeNotifications() async {
    // Request notification permission
    bool permissionGranted = await NotificationService.requestPermission();

    if (permissionGranted) {
      // Get FCM token
      String? token = await NotificationService.getFcmToken();

      if (token != null && mounted) {
        final provider = Provider.of<AppProvider>(context, listen: false);

        // Store token in provider
        provider.setFcmToken(token);

        // Send token to backend
        await provider.sendFcmTokenToServer(token);

        // Subscribe to notification topics
        // Topics: "all" for all notifications, "news" for news-specific
        await provider.subscribeToTopics(token, ['all', 'news']);
      }

      // Listen for token refresh
      NotificationService.listenToTokenRefresh((newToken) async {
        if (mounted) {
          final provider = Provider.of<AppProvider>(context, listen: false);

          provider.setFcmToken(newToken);

          // Re-register token with backend
          await provider.sendFcmTokenToServer(newToken);

          // Re-subscribe to topics
          await provider.subscribeToTopics(newToken, ['all', 'news']);
        }
      });
    } else {
      print('Notification permission denied by user');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context,provider,child){
      return provider.screens[provider.screenIndex];
    });
  }

}
