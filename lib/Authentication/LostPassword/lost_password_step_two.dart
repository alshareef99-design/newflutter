import 'package:country_icons/country_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Authentication/LostPassword/lost_password_step_one.dart';
import 'package:lsc/Authentication/LostPassword/lost_password_step_three.dart';
import 'package:lsc/Authentication/LostPassword/lost_password_step_two.dart';
import 'package:lsc/Authentication/signUp/signup_step_one.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/password_text_field.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:lsc/Widgets/ui_setting_changer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LostPasswordStepTwo extends StatefulWidget {
  final Map<String, dynamic> verifyData;
  final String username;
  final String otp;

  const LostPasswordStepTwo(
      {super.key, required this.verifyData, required this.username,required this.otp});

  @override
  State<LostPasswordStepTwo> createState() => _LostPasswordStepTwoState();
}

class _LostPasswordStepTwoState extends State<LostPasswordStepTwo> {
  final TextEditingController _otpController = TextEditingController();
  String error = "";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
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
                height: 40,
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
              TextFieldWithoutIcon(
                text: localizations.translate('otp'),
                numbersOnly: true,
                controller: _otpController,
                onTextChange: (value) {},
              ),
              SizedBox(height: error != "" ? 15 : 0),
              Text(
                error,
                style: TextStyle(
                  color: customColors.danger,
                ),
              ),
              SizedBox(height: error != "" ? 15 : 0),
              isLoading
                  ? CircularProgressIndicator(
                color: customColors.secondary,
              )
                  : DefaultButton(
                text: localizations.translate('Verify'),
                btnColor: customColors.secondary,
                btnSHColor: customColors.secondaryH,
                onTap: () async {
                  setState(() {
                    isLoading = true;
                    error = "";
                  });
                  try {
                    Map<String, String> verifyOtpData = {
                      "username": widget.username,
                      "otp": _otpController.text
                    };
                    var a =
                    await Authorization.validateOTP(verifyOtpData);
                    print(a);
                    if(a==true) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => LostPasswordStepThree(
                              phone: widget.username,
                              otp:widget.otp
                          ),
                        ),
                      );
                    }
                  } catch (ex) {
                    setState(
                          () {
                        error = ex.toString();
                        isLoading = false;
                      },
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
              isLoading
                  ? SizedBox()
                  : GestureDetector(
                onTap: () async {
                  try {
                    var a =
                    await Authorization.sendSms(widget.verifyData);
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(
                      content: Text("send successfuly"),
                      duration: Duration(
                        seconds: 3,
                      ),
                    ));
                  } catch (ex) {
                    setState(() {
                      error = ex.toString();
                    });
                  }
                },
                child: Text(
                  localizations.translate("resendOtp"),
                  style: TextStyle(
                    color: customColors.secondary.withOpacity(.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 20),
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
