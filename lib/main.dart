import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Helper/NavigationService.dart';
import 'package:lsc/Helper/database_helper.dart';
import 'package:lsc/Helper/noti_repository.dart';
import 'package:lsc/Helper/app_router.dart';
import 'package:lsc/Providers/meeting_provider.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/notification_service.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:flutter/material.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/on_boarding/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

import 'Constants/colors_schema.dart';
import 'Providers/app_localizations.dart';
import 'firebase_options.dart';
import 'Services/fcm_comment_socket_service.dart';

// Background message handler - must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if not already initialized
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  print('📨 Background message received!');
  print('Message ID: ${message.messageId}');
  print('Notification: ${message.notification?.title}');
  print('Data: ${message.data}');
  
  // Handle FCM socket messages (comment updates)
  // Note: Can't update UI from background handler, but message is queued
  // and will be processed when app opens
  
  if (!kIsWeb) {
    try {
      final databaseHelper = DatabaseHelper.instance;
      final notiRepository = NotiRepository(databaseHelper: databaseHelper);
      // You can save notification to local database here if needed
    } catch (e) {
      print('Error handling background message: $e');
    }
  }
}

late SharedPreferences prefs;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configure URL strategy for web (removes # from URLs)
  // GoRouter automatically uses path URL strategy on web
  // No additional configuration needed with go_router

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // ✅ Register background message handler for notifications when app is closed
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // Configure Firebase Messaging and request permissions
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  print('User granted permission: ${settings.authorizationStatus}');

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  try {
    String? token;
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      final String? apnsToken = await messaging.getAPNSToken();
      if (apnsToken == null) {
        print(
            'APNs token not available yet (simulator or not registered). Skipping FCM getToken.');
      } else {
        token = await messaging.getToken();
      }
    } else {
      token = await messaging.getToken();
    }
    if (token != null) {
      print('FirebaseMessaging Token: $token');
    }
  } catch (e) {
    print('Failed to get FCM token: $e');
  }

  prefs = await SharedPreferences.getInstance();
  
  // Initialize database only on non-web platforms
  DatabaseHelper? databaseHelper;
  NotiRepository? notiRepository;
  
  if (!kIsWeb) {
    databaseHelper = DatabaseHelper.instance;
    await databaseHelper.database;
    notiRepository = NotiRepository(databaseHelper: databaseHelper);
  }
  
  final notificationService = NotificationService(
    notiRepository: notiRepository,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => UiProvider()),
        ChangeNotifierProvider(
          create: (context) => NotificationProvider(
            notificationService: notificationService,
          ),
        ),
        ChangeNotifierProvider(create: (context) => PermissionsProvider()),
        ChangeNotifierProvider(create: (context) => MeetingProvider()),
      ],
      child: MyApp(
        notificationService: notificationService,
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  final NotificationService notificationService;

  const MyApp({super.key, required this.notificationService});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  void initFire() async {
    // await Firebase.initializeApp(
    //   options: DefaultFirebaseOptions.currentPlatform,
    // );
  }
  Future<void> _initializeNotifications() async {
    // Initialize notifications and load counts
    await widget.notificationService.initializeNotifications();

    // Update the notification provider with the correct counts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final notiProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        notiProvider.loadNotifications();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // initFire();
    _initializeNotifications();
    _setupFirebaseMessagingListeners();
  }

  /// Setup Firebase Messaging listeners for foreground and background
  void _setupFirebaseMessagingListeners() {
    // Note: Comment updates are now handled via Firebase Realtime Database socket
    // in FCMCommentSocketService, not through FCM messages.
    // These listeners are for general app notifications only.
    
    // ✅ Handle messages when app is in FOREGROUND
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📨 Foreground message received!');
      print('Message data: ${message.data}');
      
      // Note: Comment updates now come via Firebase Realtime Database socket,
      // not FCM. This handler is for general app notifications only.
      
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        print('Title: ${message.notification!.title}');
        print('Body: ${message.notification!.body}');
        
        // Refresh notifications
        if (mounted) {
          final notiProvider = Provider.of<NotificationProvider>(context, listen: false);
          notiProvider.loadNotifications();
        }
      }
    });

    // ✅ Handle when user taps notification (app in background)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📨 Notification clicked! App opened from background');
      print('Message data: ${message.data}');
      
      // Note: Comment updates now come via Firebase Realtime Database socket.
      // This handler is for general app notifications only.
      
      // Navigate to appropriate screen based on notification data
      if (message.data.containsKey('route')) {
        final route = message.data['route'];
        print('Navigating to: $route');
        // You can navigate to specific screens here
      }
      
      // Refresh notifications
      if (mounted) {
        final notiProvider = Provider.of<NotificationProvider>(context, listen: false);
        notiProvider.loadNotifications();
      }
    });

    // ✅ Check if app was opened from a terminated state via notification
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print('📨 App opened from terminated state via notification');
        print('Message data: ${message.data}');
        
        // Note: Comment updates now come via Firebase Realtime Database socket.
        // This handler is for general app notifications only.
        
        // Handle navigation based on the notification
        if (message.data.containsKey('route')) {
          final route = message.data['route'];
          print('Should navigate to: $route');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context, listen: true);

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    String appFontFamily = uiProvider.fontFamily;
    
    return Consumer<UiProvider>(
      builder: (context, controller, child) {
        // Create the router inside the builder to have access to context
        final router = AppRouter.createRouter(context);
        
        return MaterialApp.router(
          title: 'LSC',
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          locale: controller.locale,
          theme: ThemeData(
              cardColor: Colors.white,
              fontFamily: appFontFamily,
              tabBarTheme: TabBarThemeData(
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.black,
                  labelStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: appFontFamily),
                  unselectedLabelStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: appFontFamily),
                  unselectedLabelColor: Colors.black,
                  indicator: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [CupertinoContextMenu.kEndBoxShadow.last]),
                  dividerColor: Colors.transparent),
              appBarTheme: const AppBarTheme(
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.white,
                  scrolledUnderElevation: 10,
                  elevation: 0),
              extensions: <ThemeExtension<dynamic>>[lightTheme]),
          darkTheme: ThemeData(
              cardColor: Colors.black,
              fontFamily: appFontFamily,
              appBarTheme: const AppBarTheme(scrolledUnderElevation: 10),
              extensions: <ThemeExtension<dynamic>>[darkTheme]),
          themeMode: uiProvider.themeMode,
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );
      },
    );
  }
}
