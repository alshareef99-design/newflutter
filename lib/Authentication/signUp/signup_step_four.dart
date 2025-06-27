import 'package:flutter/material.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

class SignupStepFour extends StatefulWidget {
  final Map<String, dynamic> registrationData;

  const SignupStepFour({super.key, required this.registrationData});

  @override
  State<SignupStepFour> createState() => _SignupStepFourState();
}

class _SignupStepFourState extends State<SignupStepFour> {
  final TextEditingController _otpController = TextEditingController();
  bool isLoading = false;
  String error = "";

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      backgroundColor: customColors.primaryBG,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                localizations.translate('enter_otp'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: customColors.primaryText,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                '${localizations.translate('otp_sent_to')} ${widget.registrationData["phone"]}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: customColors.secondaryText,
                ),
              ),
              const SizedBox(height: 30),
              TextFieldWithoutIcon(
                text: localizations.translate('otp_code'),
                controller: _otpController,
                numbersOnly: true,
                onTextChange: (value) {},
              ),
              const SizedBox(height: 15),
              if (error.isNotEmpty)
                Text(
                  error,
                  style: TextStyle(color: customColors.danger, fontSize: 16),
                ),
              const SizedBox(height: 15),
              isLoading
                  ? CircularProgressIndicator(color: customColors.secondary)
                  : DefaultButton(
                      text: localizations.translate('verify_and_register'),
                      btnColor: customColors.secondary,
                      btnSHColor: customColors.secondaryH,
                      onTap: () async {
                        if (_otpController.text.isEmpty) {
                          setState(() {
                            error = localizations.translate('please_enter_otp');
                          });
                          return;
                        }

                        setState(() {
                          isLoading = true;
                          error = "";
                        });

                        try {
                          // Step 1: Validate OTP
                          final otpValidationSuccess =
                              await Authorization.validateOTP({
                            "phone": widget.registrationData["phone"],
                            "username": widget.registrationData[
                                "request_id"], // Assuming username is national ID
                            "otp": _otpController.text,
                          });

                          if (otpValidationSuccess) {
                            // Step 2: Register User
                            await Authorization.registerUser(
                                widget.registrationData);

                            if (!mounted) return;

                            await showDialog(
                              context: context,
                              builder: (ctx) => CustomAlertDialog(
                                title: localizations
                                    .translate("accountSuccessfully"),
                                description: "",
                                submitColor: customColors.primary,
                                backColor: customColors.primaryBG,
                                textColor: customColors.primaryText,
                                onConfirm: () => Navigator.of(ctx).pop(),
                              ),
                            );

                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (context) => const LoginForm()),
                              (Route<dynamic> route) => false,
                            );
                          }
                        } catch (e) {
                          setState(() {
                            error = e.toString();
                          });
                        } finally {
                          setState(() {
                            isLoading = false;
                          });
                        }
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
