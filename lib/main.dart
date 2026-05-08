import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jms/helper/style.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:jms/services/api_service.dart';
import 'package:jms/view_models/auth/otp_view_model.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/view_models/cart_view_model.dart';
import 'package:jms/view_models/chat_view_model.dart';
import 'package:jms/view_models/help_viewmodel.dart';
import 'package:jms/view_models/my_order_view_model.dart';
import 'package:jms/view_models/staff_view_model.dart';
import 'package:jms/view_models/subs_view_model.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
// ignore: depend_on_referenced_packages
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling background message: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Disable rotation
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final apiService = ApiService(baseUrl: 'https://jalmanagementsystem.com');

  // 🔹 Safe FCM initialization
  try {
    await _setupFCM();
  } catch (e, st) {
    debugPrint('Error during FCM setup: $e');
    debugPrint('Stacktrace: $st');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MyOrderViewModel(apiService)),
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
        ChangeNotifierProvider(create: (_) => StaffViewModel()),
        ChangeNotifierProvider(create: (_) => ChatViewModel()),
        ChangeNotifierProvider(create: (_) => SubscriptionViewModel()),
        ChangeNotifierProvider(create: (_) => HelpViewModel(apiService)),
        ChangeNotifierProvider(create: (_) => OtpViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

Future<void> _setupFCM() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    debugPrint("User granted permission for notifications");

    try {
      String? token = await messaging.getToken();
      debugPrint("FCM Token: $token");

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', token!);
    } catch (e) {
      debugPrint("Failed to get FCM token: $e");
    }

    // Foreground message handler
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground message: ${message.notification?.title}');
    });

    // Background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } else {
    debugPrint("🚫 User declined or has not accepted notification permissions");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.fromSeed(seedColor: appColor),
      ),
      initialRoute: AppRoutes.splashScreen,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
