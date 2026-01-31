import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/firebase_options.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/providers/notification_provider.dart';
import 'package:rawafid/screens/my_home_page.dart';
import 'package:rawafid/services/notification_service.dart';
import 'package:sizer/sizer.dart';
/// Background message handler for FCM
/// Must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('Background message received: ${message.notification?.title}');
}

/// Global navigator key for navigation from notification handlers
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize notification service
  await NotificationService.initialize(navKey: navigatorKey);

  // Create notification provider instance
  final notificationProvider = NotificationProvider();
  await notificationProvider.initialize();

  // Set notification provider in service for saving notifications
  NotificationService.notificationProvider = notificationProvider;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider.value(value: notificationProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
  return Sizer(
      builder: (context, orientation, deviceType){
        // Print to verify theme is applied
        print("🎨 App Theme: Dark Navy & Gold (Website Match)");
        print("🔤 Font Family: Cairo");

        return MaterialApp(
          navigatorKey: navigatorKey, // Add navigator key for notification navigation
          debugShowCheckedModeBanner: false,
          title: 'Rawafid',
          theme: AppTheme.darkTheme, // Use centralized dark theme matching website
          home:  MyHomePage(),
        );
      });
  }
}
