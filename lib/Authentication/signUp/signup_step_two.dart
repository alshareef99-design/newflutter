import 'package:flutter/material.dart';
import 'package:lsc/Authentication/signUp/signup_step_three.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';

class SignUpStepTwo extends StatefulWidget {
  final String phone;
  final String id;
  final String? nafathRequestId;

  const SignUpStepTwo(
      {super.key, required this.phone, required this.id, this.nafathRequestId});

  @override
  _SignUpStepTwoState createState() => _SignUpStepTwoState();
}

class _SignUpStepTwoState extends State<SignUpStepTwo> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: customColors.tertiaryBG,
      appBar: AppBar(
        title: Text(localizations.translate('enter-otp')),
        backgroundColor: customColors.secondary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${localizations.translate("enter-otp-sent-to")} ${widget.phone}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),
            PinCodeTextField(
              appContext: context,
              length: 6,
              obscureText: false,
              animationType: AnimationType.fade,
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(5),
                fieldHeight: 50,
                fieldWidth: 40,
                activeFillColor: Colors.white,
                inactiveFillColor: Colors.grey.shade100,
                selectedFillColor: Colors.white,
              ),
              animationDuration: const Duration(milliseconds: 300),
              backgroundColor: Colors.transparent,
              enableActiveFill: true,
              controller: _pinController,
              onChanged: (value) {
                setState(() {});
              },
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : DefaultButton(
                    text: localizations.translate('next'),
                    onTap: () async {
                      setState(() {
                        _isLoading = true;
                      });
                      try {
                        await Authorization.validateOTP({
                          'phone': widget.phone,
                          'otp': _pinController.text
                        });
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SignUpStepThree(
                                      id: widget.id,
                                      phone: widget.phone,
                                      nafathRequestId: widget.nafathRequestId,
                                    )));
                      } catch (ex) {
                        showDialog(
                            context: context,
                            builder: (context) => CustomAlertDialog(
                                  title: localizations.translate("globalError"),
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
                    btnColor: _pinController.text.length >= 4
                        ? customColors.primary
                        : Colors.grey,
                    btnSHColor: Colors.transparent,
                    isEnabled: _pinController.text.length >= 4),
          ],
        ),
      ),
    );
  }
}
