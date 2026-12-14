// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import '../utils/app_config.dart';
//
// class PushNotificationService {
//   final pref = AppConfig().preferences!;
//   final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//   final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//   Future<void> init() async {
//     // Initialize local notifications
//     const AndroidInitializationSettings initializationSettingsAndroid =
//     AndroidInitializationSettings('@mipmap/ic_launcher');
//
//     const InitializationSettings initializationSettings =
//     InitializationSettings(android: initializationSettingsAndroid);
//
//     await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
//
//     // Request permissions (Android 13+ and iOS)
//     await _fcm.requestPermission();
//
//     // Create notification channel (Android 8+)
//     const AndroidNotificationChannel channel = AndroidNotificationChannel(
//       'high_importance_channel',
//       'High Importance Notifications',
//       importance: Importance.high,
//     );
//
//     await _flutterLocalNotificationsPlugin
//         .resolvePlatformSpecificImplementation<
//         AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);
//
//     // Get FCM token safely
//     try {
//       String? token = await _fcm.getToken();
//       debugPrint('🔑 FCM Token: $token');
//       await pref.setString(AppConfig.deviceToken, token ?? '');
//     } catch (e) {
//       debugPrint('❌ Error getting FCM token: $e');
//       await pref.setString(AppConfig.deviceToken, '');
//     }
//
//     // Foreground notification listener
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       debugPrint('📥 Foreground message: ${message.notification?.title}');
//       _showNotification(message);
//     });
//
//     // App opened from background
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       debugPrint('📤 Opened from background: ${message.notification?.title}');
//     });
//   }
//
//   void _showNotification(RemoteMessage message) async {
//     final notification = message.notification;
//     final android = notification?.android;
//
//     if (notification != null && android != null) {
//       await _flutterLocalNotificationsPlugin.show(
//         notification.hashCode,
//         notification.title,
//         notification.body,
//         const NotificationDetails(
//           android: AndroidNotificationDetails(
//             'high_importance_channel',
//             'High Importance Notifications',
//             importance: Importance.high,
//             priority: Priority.high,
//           ),
//         ),
//       );
//     }
//   }
// }
