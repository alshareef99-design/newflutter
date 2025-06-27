import 'package:flutter/material.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/branches.dart';
import 'package:lsc/Models/drop_down_item.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/drop_down_items.dart';
import 'package:lsc/Widgets/password_text_field.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

class LostPasswordStepThree extends StatefulWidget {
  final String phone;
  final String otp;

  const LostPasswordStepThree(
      {super.key, required this.phone, required this.otp});

  @override
  State<LostPasswordStepThree> createState() => _LostPasswordStepThreeState();
}

class _LostPasswordStepThreeState extends State<LostPasswordStepThree> {
  bool isLoading = false;
  String error = "";
  TextEditingController password = TextEditingController();
  TextEditingController confirmPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  bool validateForm() {
    setState(() {
      error = "";
    });

    if (password.text.length < 8) {
      setState(() {
        error = "Password must be at least 8 characters.";
      });
    }
    if (password.text != confirmPassword.text) {
      print("password");
      setState(() {
        error = "Passwords do not match.";
      });
    }
    if (error == "") {
      return true;
    } else {
      return false;
    }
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
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    localizations.translate('lastStep'),
                    style: TextStyle(
                      fontSize: 22,
                      fontFamily: uiProvider.fontFamily,
                      fontWeight: FontWeight.w600,
                      color: customColors.primaryText,
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  PasswordTextField(
                    text: localizations.translate('password'),
                    controller: password,
                    onTextChange: (value) {},
                  ),
                  const SizedBox(height: 15),
                  PasswordTextField(
                    text: localizations.translate('confirmPassword'),
                    controller: confirmPassword,
                    onTextChange: (value) {},
                  ),
                  const SizedBox(height: 15),
                  Text(
                    error,
                    style: TextStyle(color: customColors.primary, fontSize: 18),
                  ),
                  const SizedBox(height: 15),
                  isLoading
                      ? CircularProgressIndicator(color: customColors.secondary)
                      : DefaultButton(
                          text: localizations.translate('resetPassword'),
                          btnColor: customColors.secondary,
                          btnSHColor: customColors.secondaryH,
                          onTap: () async {
                            if (validateForm()) {
                              setState(() => isLoading = true);
                              try {
                                Map<String, dynamic> resetData = {
                                  "phone": widget.phone, // Or username
                                  "username": widget.phone,
                                  "password": password.text,
                                  "otp": widget.otp,
                                };

                                await Authorization.resetPassword(resetData);
                                setState(() => isLoading = false);
                                if (!mounted) return;

                                await showDialog(
                                  barrierColor: Colors.black26,
                                  context: context,
                                  builder: (cont) {
                                    return CustomAlertDialog(
                                      title: localizations
                                          .translate("PasswordSuccessfully"),
                                      description: "",
                                      backColor: customColors.secondaryBG,
                                      height: 180,
                                      confirmText:
                                          localizations.translate("itsOk"),
                                      submitColor: customColors.primary,
                                      textColor: customColors.primaryText,
                                      pop: true,
                                      onConfirm: () {},
                                    );
                                  },
                                );
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (context) => const LoginForm(),
                                  ),
                                  (Route<dynamic> route) => false,
                                );
                              } catch (ex) {
                                setState(() {
                                  error = ex.toString();
                                  isLoading = false;
                                });
                              }
                            }
                          },
                        ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
