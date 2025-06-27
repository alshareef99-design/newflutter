import 'package:flutter/material.dart';
import 'package:lsc/Authentication/signUp/signup_step_two.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import 'nafath_verification_dialog.dart';

class SignUpStepOne extends StatefulWidget {
  const SignUpStepOne({super.key});

  @override
  State<SignUpStepOne> createState() => _SignUpStepOneState();
}

class _SignUpStepOneState extends State<SignUpStepOne> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String? _nafathRequestId;
  bool _isLoading = false;

  void onIdChange(String val) {
    setState(() {});
  }

  void onPhoneChange(String val) {
    setState(() {});
  }

  void _handleNafathVerification() {
    if (_idController.text.isEmpty) {
      // Show error or disable button
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => NafathVerificationDialog(
        nationalId: _idController.text,
        onSuccess: (requestId) {
          setState(() {
            _nafathRequestId = requestId;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: customColors.tertiaryBG,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const Image(
                  image: AssetImage("assets/Images/logo_eng.png"),
                  width: 200,
                ),
                Text(
                  localizations.translate("createAccount"),
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  height: 20,
                ),
                Column(
                  children: [
                    TextFieldWithoutIcon(
                      text: localizations.translate('idNumber'),
                      controller: _idController,
                      onTextChange: onIdChange,
                    ),
                    const SizedBox(height: 20),
                    if (_nafathRequestId == null)
                      DefaultButton(
                        text: localizations.translate('verify-with-nafath'),
                        onTap: _handleNafathVerification,
                        btnColor: _idController.text.isNotEmpty
                            ? customColors.primary
                            : Colors.grey,
                        btnSHColor: Colors.transparent,
                        isEnabled: _idController.text.isNotEmpty,
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: customColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: customColors.success),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle,
                                color: customColors.success),
                            const SizedBox(width: 8),
                            Text(
                              localizations.translate('nafath-verified'),
                              style: TextStyle(color: customColors.success),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFieldWithoutIcon(
                      text: localizations.translate('phone'),
                      controller: _phoneController,
                      onTextChange: onPhoneChange,
                    ),
                    const SizedBox(height: 20),
                    if (_isLoading)
                      const CircularProgressIndicator()
                    else
                      DefaultButton(
                        text: localizations.translate('next'),
                        onTap: () async {
                          setState(() {
                            _isLoading = true;
                          });
                          try {
                            await Authorization.sendSms({
                              'phone': _phoneController.text,
                              'id': _idController.text
                            });
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => SignUpStepTwo(
                                          phone: _phoneController.text,
                                          id: _idController.text,
                                          nafathRequestId: _nafathRequestId,
                                        )));
                          } catch (ex) {
                            showDialog(
                                context: context,
                                builder: (context) => CustomAlertDialog(
                                      title: localizations
                                          .translate("globalError"),
                                      description: ex.toString(),
                                      onConfirm: () {},
                                      backColor: customColors.tertiaryBG,
                                      textColor: customColors.primary,
                                    ));
                          } finally {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        },
                        btnColor: _phoneController.text.isNotEmpty &&
                                _idController.text.isNotEmpty &&
                                _nafathRequestId != null
                            ? customColors.primary
                            : Colors.grey,
                        btnSHColor: Colors.transparent,
                        isEnabled: _phoneController.text.isNotEmpty &&
                            _idController.text.isNotEmpty &&
                            _nafathRequestId != null,
                      )
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
