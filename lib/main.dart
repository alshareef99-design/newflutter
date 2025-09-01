import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Fragments/main_fragment.dart';
import 'package:lsc/Helper/NavigationService.dart';
import 'package:lsc/Helper/database_helper.dart';
import 'package:lsc/Helper/noti_repository.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Providers/meeting_provider.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/notification_service.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:flutter/material.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/on_boarding/language_selection_screen.dart';
import 'package:lsc/on_boarding/on_boarding_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Models/app_colors.dart';
import 'Constants/colors_schema.dart';
import 'Providers/app_localizations.dart';
import 'firebase_options.dart';
late SharedPreferences  prefs ;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Example: Get the FCM token (just to use the import)
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  String? token = await messaging.getToken();
  print("FirebaseMessaging Token: $token");

  // Example: Request permission (iOS and web primarily)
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
  prefs = await SharedPreferences.getInstance();
  final databaseHelper = DatabaseHelper.instance;
  await databaseHelper.database;
  final notiRepository = NotiRepository(databaseHelper: databaseHelper);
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

  @override
  void initState() {
    super.initState();
    // initFire();
    _initializeNotifications();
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
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context, listen: true);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    bool isLoggedIn = userProvider.currentUser != null;

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    String appFontFamily = uiProvider.fontFamily;
    return Consumer<UiProvider>(
      builder: (context, controller, child) {
        return MaterialApp(
          title: 'LSC',
          navigatorKey:NavigationService.navigatorKey,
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
                  fontFamily: appFontFamily
                ),
                unselectedLabelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    fontFamily: appFontFamily
                ),
                unselectedLabelColor: Colors.black ,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    CupertinoContextMenu.kEndBoxShadow.last
                  ]
                ),
                    dividerColor: Colors.transparent
              ),
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.white,
                  surfaceTintColor: Colors.white,
                  scrolledUnderElevation: 10,

                elevation: 0
              ),
              extensions:  <ThemeExtension<dynamic>>[lightTheme]),
          darkTheme: ThemeData(
            cardColor: Colors.black,
              fontFamily: appFontFamily,
              appBarTheme: AppBarTheme(

                scrolledUnderElevation: 10
              ),
              extensions:  <ThemeExtension<dynamic>>[darkTheme]),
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
          home: isLoggedIn && uiProvider.isLangSet
              ? MainFragment(
                  indexToStart: userProvider.isSubscribed ? 0 : 0,
                )
              :LanguageScreen()/* const LoginForm()*/,
        );
      },
    );
  }

}



