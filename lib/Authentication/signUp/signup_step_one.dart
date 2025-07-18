import 'package:flutter/material.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Authentication/signUp/signup_step_two.dart';
import 'package:lsc/Pages/Profile/view_user_data.dart';
import 'package:lsc/Widgets/count_down_timer.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:lsc/Widgets/ui_setting_changer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';
import '../../Tunnels/auth.dart';

class SignUpStepOne extends StatefulWidget {
  const SignUpStepOne({super.key});

  @override
  State<SignUpStepOne> createState() => _SignUpStepOneState();
}

class _SignUpStepOneState extends State<SignUpStepOne> {
  final TextEditingController _nationalIDTextController =
      TextEditingController();
  String error = "";
  String verificationCode = "";
  String request_id = "";
  bool isLoading = false;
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
    "aud":
        "https://takamol.lsc-sa.net/api/method/lsc_api.lsc_api.nafath_callback.receive_callback",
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

  @override
  void initState() {
    super.initState();
    // _nationalIDTextController.text = "2179073586";
  }

  resetForm() {
    print("object");
    setState(() {
      verificationCode = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    return Scaffold(
      backgroundColor: customColors.tertiaryBG,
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
              Container(
                width: 135,
                height: 135,
                margin: const EdgeInsets.only(
                  bottom: 30,
                ),
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/Images/logo_mini.png'),
              ),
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
                        const SizedBox(
                          height: 15,
                        ),
                        Text(
                          verificationCode,
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w600,
                            color: customColors.secondary,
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
                              error = isAR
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
                                      callBackValue: value,
                                      RequestID: request_id),
                                ),
                              );
                            });
                          },
                        ),
                        const SizedBox(height: 60),
                      ],
                    )
                  : Column(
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
                        TextFieldWithoutIcon(
                          text: localizations.translate('idNumber'),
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
                            ? CircularProgressIndicator(
                                color: customColors.secondary)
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
                                    await prefs.setString("verificationCode",
                                        res["verification_code"]);
                                    setState(
                                      () {
                                        isLoading = false;
                                        timerStartTime = DateTime.now();
                                        verificationCode =
                                            res["verification_code"];
                                        request_id = res["request_id"];
                                      },
                                    );
                                  } catch (ex) {
                                    if (ex.toString().contains("Nafath API")) {
                                      setState(
                                        () {
                                          isLoading = false;
                                          timerStartTime = DateTime.now();
                                          verificationCode = prefs
                                              .getString("verificationCode")!;
                                          request_id =
                                              prefs.getString("request_id")!;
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
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                      builder: (context) => const LoginForm()));
                },
                child: Text(
                  localizations.translate("HaveAcc"),
                  style: TextStyle(
                    color: customColors.secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 50),
                child: const UiSettingChanger(),
              )
            ],
          ),
        ),
      ),
    );
  }
}
