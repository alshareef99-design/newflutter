import 'package:country_icons/country_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Authentication/LostPassword/lost_password_step_one.dart';
import 'package:lsc/Authentication/signUp/signup_step_one.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/password_text_field.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:lsc/Widgets/ui_setting_changer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Fragments/main_fragment.dart';
import '../Models/app_colors.dart';
import '../Providers/app_localizations.dart';
import '../Providers/noti_provider.dart';
import '../Providers/ui_provider.dart';
import '../Providers/user_provider.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final TextEditingController _usernameTextController = TextEditingController();
  final TextEditingController _passwordTextController = TextEditingController();
  String error = "";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // _usernameTextController.text = "1097237042";
    // _usernameTextController.text = "2179073586";
    // _passwordTextController.text = "Shareef1@";

    // _usernameTextController.text = "2189073586";
    // _passwordTextController.text = "As@01203904426";
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final notiProvider = Provider.of<NotificationProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: false);
    bool isAR = uiProvider.isAr;
    bool isDark = uiProvider.isDarkMode;
    String appFontFamily = uiProvider.fontFamily;
    return Scaffold(
      backgroundColor: customColors.primaryBG,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          reverse: true,
          padding: const EdgeInsets.symmetric(
            horizontal: 30,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                height: 30,
              ),
              Align(
                alignment: isAR ? Alignment.centerLeft : Alignment.centerRight,
                child: GestureDetector(
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    if (isAR) {
                      await prefs.setString('language', 'en');
                      uiProvider.changeLanguage(const Locale('en'));
                    } else {
                      await prefs.setString('language', 'ar');
                      uiProvider.changeLanguage(const Locale('ar'));
                    }
                  },
                  child: Text(
                    isAR ? 'English' : 'عربي',
                    style: TextStyle(
                      color: customColors.primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 135,
                height: 135,
                margin: const EdgeInsets.only(
                  bottom: 25,
                ),
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/Images/logo_mini.png'),
              ),
              Text(
                localizations.translate('welcomeBack'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: customColors.primaryText,
                  fontFamily: appFontFamily,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                localizations.translate('signInDesc'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w300,
                  color: customColors.secondaryText,
                  fontFamily: appFontFamily,
                ),
              ),
              const SizedBox(
                height: 25,
              ),
              TextFieldWithoutIcon(
                text: localizations.translate('idNumber'),
                controller: _usernameTextController,
                onTextChange: (value) {},
              ),
              const SizedBox(height: 30),
              PasswordTextField(
                text: localizations.translate('password'),
                controller: _passwordTextController,
                onTextChange: (value) {},
              ),
              const SizedBox(height: 15),
              Text(
                error,
                style: TextStyle(
                  color: customColors.danger,
                ),
              ),
              const SizedBox(height: 15),
              isLoading
                  ? GestureDetector(
                      onTap: () {
                        setState(() {
                          isLoading = false;
                        });
                      },
                      child: CircularProgressIndicator(
                        color: customColors.secondary,
                      ),
                    )
                  : DefaultButton(
                      text: localizations.translate('signInText'),
                      btnColor: customColors.secondary,
                      btnSHColor: customColors.secondaryH,
                      onTap: () async {
                        setState(() {
                          isLoading = true;
                          error = "";
                        });
                        try {
                          Map<String, dynamic> res = await Authorization.login(
                              _usernameTextController.text,
                              _passwordTextController.text);
                          final SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          await prefs.setString(
                              'server_url', res['server_url']);
                          final notificationService =
                              Provider.of<NotificationProvider>(context,
                                      listen: false)
                                  .notificationService;
                          await notificationService.initializeNotifications();
                          setState(() {
                            isLoading = false;
                          });
                          userProvider.loginUser(
                              res["user"],
                              res["subscription"],
                              res["token"],
                              res["responseMessage"]);

                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => MainFragment(
                                indexToStart: userProvider.isSubscribed ? 0 : 0,
                              ),
                            ),
                            (route) => false,
                          );
                        } catch (ex) {
                          setState(
                            () {
                              if (ex.toString().contains(
                                  "message: Invalid email or password.")) {
                                error = "Invalid email or password";
                              } else {
                                error = ex.toString();
                              }
                              isLoading = false;
                            },
                          );
                        }
                      },
                    ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const SignUpStepOne()));
                },
                child: Text(
                  localizations.translate("dontHaveAcc"),
                  style: TextStyle(
                    color: customColors.secondary.withOpacity(.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const LostPasswordStepOne()));
                },
                child: Text(
                  localizations.translate("forgotPassword"),
                  style: TextStyle(
                    color: customColors.secondary.withOpacity(.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 30),
                child: const UiSettingChanger(),
              )
            ],
          ),
        ),
      ),
    );
  }
}
