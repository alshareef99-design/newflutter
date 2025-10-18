import 'package:country_icons/country_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:lsc/Authentication/LostPassword/lost_password_step_one.dart';
import 'package:lsc/Authentication/signUp/signup_step_one.dart';
import 'package:lsc/Authentication/signUp/signup_step_two.dart';
import 'package:lsc/Constants/api_config.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/Widgets/background_auth.dart';
import 'package:lsc/Widgets/count_down_timer.dart';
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
import '../Services/fcm_comment_socket_service.dart';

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

  int index = 0;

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
      //backgroundColor: customColors.primaryBG,
      resizeToAvoidBottomInset: true,
      body: BackgroundAuth(
          child: DefaultTabController(
        length: 2,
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
            Container(
              padding: EdgeInsets.symmetric(vertical: 5, horizontal: 5),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  color: OldLightMode.tabBar),
              child: TabBar(
                tabs: [
                  Tab(
                    text: localizations.translate('signInText'),
                  ),
                  Tab(
                    text: localizations.translate('createNewAccount'),
                  ),
                ],
                onTap: (value) {
                  setState(() {
                    index = value;
                  });
                },
              ),
            ),
            SizedBox(
              height: 15,
            ),
            if (index == 0)
              buildLogin(localizations)
            else
              buildCreantNewAccount(localizations),
          ],
        ),
      )),
    );
  }

  String verificationCode = "";
  final TextEditingController _nationalIDTextController =
      TextEditingController();
  String request_id = "";
  Map<String, dynamic> callBackValue = {
    "iqamaExpiryDateH": "10-06-1447",
    "sub": "2179073586",
    "lastName": "الشريف",
    "iqamaExpiryDateG": "01-12-2025",
    "iqamaIssueDateH": "25-10-1420",
    "gender": "M",
    "dateOfBirthG": "12-10-2001",
    "transId": "00832000-0c11-2140-000b-48955b8c5577",
    "dateOfBirthH": "25-07-1422",
    "iqamaIssueDateG": "01-02-2000",
    "iss": "https://nafath.api.elm.sa",
    "iqamaIssuePlaceDesc": "جوازات جده",
    "thirdName": "سعدالدين",
    "nationalityCode": "102",
    "englishThirdName": "SAAD ALDEEN",
    "exp": "1748332036",
    "iat": "1748331886",
    "jti": "05c838b1-a0a2-48df-a2dc-6c693c69e734",
    "secondName": "خالد",
    "englishLastName": "ALSHARIF",
    "englishFirstName": "OMAR",
    "iqamaVersionNumber": "7",
    "iqamaIssuePlaceCode": "4031",
    "aud": ApiConfig.nafathCallbackUrl,
    "firstName": "عمر",
    "nbf": "1748331886",
    "PersonId": "2179073586",
    "ServiceName": "DigitalServiceEnrollmentWithoutBio",
    "iqamaNumber": "2179073586",
    "nationalityDesc": "الاردن",
    "jwks_uri": "https://nafath.api.elm.sa/api/v1/mfa/jwk",
    "englishSecondName": "KHALID",
    "status": "COMPLETED"
  };

  var timerStartTime;

  resetForm() {
    print("object");
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        setState(() {
          verificationCode = "";
        });
      },
    );
  }

  Widget buildCreantNewAccount(AppLocalizations localizations) {
    return Column(
      children: [
        verificationCode != ""
            ? Column(
                children: [
                  Text(
                    localizations.translate('verification_code'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: customColors.primaryText,
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        'assets/Images/nafaz_icon.png',
                        width: 48,
                        height: 48,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: Text(
                          localizations.translate('verification_code_message'),
                          style: TextStyle(
                            fontSize: 16,
                            overflow: TextOverflow.clip,
                            fontWeight: FontWeight.w600,
                            color: customColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  Container(
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: customColors.secondary)),
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      verificationCode,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  CountdownTimer(
                    minutes: 2,
                    startTime: timerStartTime,
                    completeText:
                        localizations.translate('verification_complete'),
                    recallID: request_id,
                    onTimeEnded: resetForm,
                    onRejected: (value) {
                      setState(() {
                        error = uiProviderL.isAr
                            ? "تم رفض التحقق من الرقم الهوية"
                            : "Nafath Verification was rejected.";
                        verificationCode = "";
                      });
                    },
                    onCallback: (value) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignupStepTwo(
                                callBackValue: value, RequestID: request_id),
                          ),
                        );
                      });
                    },
                  ),
                  const SizedBox(height: 60),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.translate('Signup'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: customColors.primaryText,
                    ),
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  Text(
                    localizations.translate('idNumber'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: customColors.primaryText,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  TextFieldWithoutIcon(
                    hint: localizations.translate('idNumber'),
                    controller: _nationalIDTextController,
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
                      ? CircularProgressIndicator(color: customColors.secondary)
                      : DefaultButton(
                          text: localizations.translate('Verify'),
                          btnColor: customColors.secondary,
                          btnSHColor: customColors.secondaryH,
                          onTap: () async {
                            setState(() {
                              isLoading = true;
                              error = "";
                            });
                            final SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            try {
                              Map<String, dynamic> res =
                                  await Authorization.verify(
                                      _nationalIDTextController.text);
                              await prefs.setString(
                                  "request_id", res["request_id"]);
                              await prefs.setString(
                                  "verificationCode", res["verification_code"]);
                              setState(
                                () {
                                  isLoading = false;
                                  timerStartTime = DateTime.now();
                                  verificationCode = res["verification_code"];
                                  request_id = res["request_id"];
                                },
                              );
                            } catch (ex) {
                              if (ex.toString().contains("Nafath API")) {
                                setState(
                                  () {
                                    isLoading = false;
                                    timerStartTime = DateTime.now();
                                    verificationCode =
                                        prefs.getString("verificationCode")!;
                                    request_id = prefs.getString("request_id")!;
                                  },
                                );
                              } else {
                                setState(
                                  () {
                                    error = ex.toString();
                                    isLoading = false;
                                  },
                                );
                              }
                            }
                          },
                        ),
                ],
              ),
        const SizedBox(height: 20),
        /* GestureDetector(
          onTap: () {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (context) => const LoginForm()));
          },
          child: Row(
            children: [
              Text(
                localizations.translate("HaveAcc"),
                style: TextStyle(
                  color: customColors.secondaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                localizations.translate("signInBtn"),
                style: TextStyle(
                  color: customColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),*/
        Container(
          margin: const EdgeInsets.only(top: 50),
          child: const UiSettingChanger(),
        )
      ],
    );
  }

  bool isRememberMe = false;

  Widget buildLogin(AppLocalizations localizations) {
    return Column(
      children: [
        Text(
          localizations.translate('welcomeBack'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: customColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          localizations.translate('signInDesc'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: customColors.secondaryText,
            //fontFamily: appFontFamily,
          ),
        ),
        const SizedBox(
          height: 25,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            localizations.translate("idNumber"),
            style: TextStyle(
              color: customColors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 5,
        ),
        TextFieldWithoutIcon(
          hint: localizations.translate('idNumber'),
          controller: _usernameTextController..text = '2179073586',
          onTextChange: (value) {},
        ),
        const SizedBox(height: 30),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            localizations.translate("password"),
            style: TextStyle(
              color: customColors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 5,
        ),
        PasswordTextField(
          hint: localizations.translate('password'),
          controller: _passwordTextController..text = 'Shareef1@',
          onTextChange: (value) {},
        ),
        SizedBox(
          height: 5,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const LostPasswordStepOne()));
                },
                child: Text(
                  localizations.translate("forgotPassword"),
                  style: TextStyle(
                    color: customColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              MyContainer(
                onTap: () {
                  setState(() {
                    isRememberMe = !isRememberMe;
                  });
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      localizations.translate("rememberMe"),
                      style: TextStyle(
                        color: customColors.primaryText,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IgnorePointer(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: isRememberMe,
                          onChanged: (bool? value) {},
                          activeColor: customColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                    await prefs.setString('server_url', res['server_url']);
                    
                    // Get Firebase token from login response
                    final firebaseToken = res['responseMessage']?['firebase_token'];
                    
                    // Initialize FCM with backend's Firebase token for authentication
                    final fcmCommentService = FCMCommentSocketService();
                    await fcmCommentService.initializeWithToken(firebaseToken);
                    
                    final notificationService =
                        Provider.of<NotificationProvider>(context,
                                listen: false)
                            .notificationService;
                    await notificationService.initializeNotifications();
                    setState(() {
                      isLoading = false;
                    });
                    
                    // Save user data to SharedPreferences FIRST
                    user.loginUser(res["user"], res["subscription"],
                        res["token"], res["responseMessage"], isRememberMe);
                    
                    print('✅ User data saved to SharedPreferences');
                    
                    // Register FCM device token with backend AFTER user data is saved
                    await fcmCommentService.registerDeviceTokenWithBackend();

                    // Use GoRouter instead of Navigator.pushAndRemoveUntil
                    if (mounted) {
                      context.go('/home');
                    }
                  } catch (ex) {
                    setState(
                      () {
                        if (ex
                            .toString()
                            .contains("message: Invalid email or password.")) {
                          error = "Invalid id or password";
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
/*      GestureDetector(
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
      const SizedBox(height: 20),*/

        Container(
          margin: const EdgeInsets.only(top: 30),
          child: const UiSettingChanger(),
        )
      ],
    );
  }
}
