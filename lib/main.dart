import 'dart:ui' as ui;

import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/providers/auth_provider.dart';
import 'controllers/providers/categories_provider.dart';
import 'controllers/providers/connectivity_provider.dart';
import 'controllers/providers/corrective_actions_provider.dart';
import 'controllers/routes/app_router.dart';
import 'utils/app_config.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   debugPrint("Handling a background message: ${message.messageId}");
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // await Firebase.initializeApp(
  //   options: FirebaseOptions(
  //       apiKey: "AIzaSyDQ0e7BBapvvoIVf-aABBnd3m5jPbFpRUs",
  //       authDomain: "quantilab-97e1f.firebaseapp.com",
  //       projectId: "quantilab-97e1f",
  //       storageBucket: "quantilab-97e1f.firebasestorage.app",
  //       messagingSenderId: "358630574490",
  //       appId: "1:358630574490:web:0ce1bf5c852c41c84a9223",
  //       measurementId: "G-E2H4VV2P14"
  //   ),
  // );
  //
  // // Register background handler only once
  // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize SharedPreferences before runApp
  AppConfig().preferences = await SharedPreferences.getInstance();

  // Initialize push notifications before app starts
  // await PushNotificationService().init();

  await Hive.initFlutter();
  await Hive.openBox("auditBox");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return FlutterSizer(builder: (context, orientation, screenType) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => InternetProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => CategoriesProvider()),
          ChangeNotifierProvider(create: (_) => CorrectiveActionsProvider())
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          scrollBehavior: MyCustomScrollBehavior(),
        ),
      );
    });
  }
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<ui.PointerDeviceKind> get dragDevices => {
    ui.PointerDeviceKind.touch,
    ui.PointerDeviceKind.mouse,
    ui.PointerDeviceKind.trackpad,
  };
}