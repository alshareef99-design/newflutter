import 'package:country_icons/country_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Authentication/LostPassword/lost_password_step_one.dart';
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

class LostPasswordStepOne extends StatefulWidget {
  const LostPasswordStepOne({super.key});

  @override
  State<LostPasswordStepOne> createState() => _LostPasswordStepOneState();
}

class _LostPasswordStepOneState extends State<LostPasswordStepOne> {
  final TextEditingController _usernameTextController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  String error = "";
  bool isLoading = false;
  String verifyWith = "id";

  @override
  void initState() {
    super.initState();
    // _usernameTextController.text = "2179073586";
    // _phoneNumberController.text = "2179073586";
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
              Align(
                alignment: isAR ? Alignment.centerRight : Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(
                    !isAR ? Icons.arrow_forward : Icons.arrow_back,
                    color: customColors.secondary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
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
              verifyWith == "phone"
                  ? TextFieldWithoutIcon(
                      text: localizations.translate('phone'),
                      numbersOnly: true,
                      prefixText: "+966",
                      controller: _phoneNumberController,
                      onTextChange: (value) {},
                    )
                  : TextFieldWithoutIcon(
                      text: localizations.translate('idNumber'),
                      numbersOnly: true,
                      controller: _usernameTextController,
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
                        if (_phoneNumberController.text.isNotEmpty ||
                            _usernameTextController.text.isNotEmpty) {
                          setState(() {
                            isLoading = true;
                            error = "";
                          });
                          try {
                            Map<String, dynamic> verifyData = {};
                            if (verifyWith == "phone") {
                              verifyData = {
                                "phone_number": _phoneNumberController.text,
                                "sms_type": "forget_password"
                              };
                            } else {
                              verifyData = {
                                "username": _usernameTextController.text,
                                "sms_type": "forget_password"
                              };
                            }
                            var a = await Authorization.sendSms(verifyData);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => LostPasswordStepTwo(
                                  otp: a ?? "0",
                                  verifyData: verifyData,
                                  username: verifyWith == "phone"
                                      ? _phoneNumberController.text
                                      : _usernameTextController.text,
                                ),
                              ),
                            );
                          } catch (ex) {
                            setState(
                              () {
                                error = ex.toString();
                                isLoading = false;
                              },
                            );
                          }
                        } else {
                          setState(
                            () {
                              error = verifyWith == "phone"
                                  ? localizations.translate("phone")
                                  : localizations.translate("idNumber");
                              isLoading = false;
                            },
                          );
                        }
                      },
                    ),
              const SizedBox(height: 20),
              // isLoading
              //     ? const SizedBox()
              //     : GestureDetector(
              //         onTap: () {
              //           setState(() {
              //             if (verifyWith == "phone") {
              //               verifyWith = "id";
              //             } else {
              //               verifyWith = "phone";
              //             }
              //           });
              //         },
              //         child: Text(
              //           verifyWith == "phone"
              //               ? localizations.translate("usernameInstead")
              //               : localizations.translate("phoneInstead"),
              //           style: TextStyle(
              //             color: customColors.secondary.withOpacity(.7),
              //             fontSize: 14,
              //             fontWeight: FontWeight.w600,
              //           ),
              //         ),
              //       ),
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
