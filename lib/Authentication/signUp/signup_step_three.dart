import 'package:flutter/material.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/password_strength_indicator.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

class SignUpStepThree extends StatefulWidget {
  final String id;
  final String phone;
  final String? nafathRequestId;

  const SignUpStepThree(
      {super.key, required this.id, required this.phone, this.nafathRequestId});

  @override
  _SignUpStepThreeState createState() => _SignUpStepThreeState();
}

class _SignUpStepThreeState extends State<SignUpStepThree> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  int _passwordStrength = 0;

  void _checkPasswordStrength(String password) {
    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^\w\s]').hasMatch(password)) score++;
    setState(() {
      _passwordStrength = score;
    });
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;
    bool passwordsMatch =
        _passwordController.text == _confirmPasswordController.text;

    return Scaffold(
      backgroundColor: customColors.tertiaryBG,
      appBar: AppBar(
        title: Text(localizations.translate('complete-your-profile')),
        backgroundColor: customColors.secondary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextFieldWithoutIcon(
              text: localizations.translate('email'),
              controller: _emailController,
              onTextChange: (val) {
                setState(() {});
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              onChanged: _checkPasswordStrength,
              decoration: InputDecoration(
                labelText: localizations.translate('password'),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            PasswordStrengthIndicator(strength: _passwordStrength),
            const SizedBox(height: 20),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              onChanged: (val) {
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: localizations.translate('confirmPassword'),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
              ),
            ),
            if (!passwordsMatch && _confirmPasswordController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  localizations.translate('passwords_do_not_match'),
                  style: TextStyle(color: customColors.danger),
                ),
              ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : DefaultButton(
                    text: localizations.translate('register'),
                    onTap: () async {
                      if (!passwordsMatch) return;
                      setState(() {
                        _isLoading = true;
                      });
                      try {
                        await Authorization.registerUser({
                          'id_number': widget.id,
                          'phone': widget.phone,
                          'email': _emailController.text,
                          'password': _passwordController.text,
                          'request_id': widget.nafathRequestId,
                        });
                        // On success, navigate to login
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginForm()),
                          (Route<dynamic> route) => false,
                        );
                      } catch (e) {
                        showDialog(
                          context: context,
                          builder: (context) => CustomAlertDialog(
                            title: localizations.translate("globalError"),
                            description: e.toString(),
                            onConfirm: () {},
                            backColor: customColors.tertiaryBG,
                            textColor: customColors.primary,
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
                    },
                    btnColor: passwordsMatch &&
                            _passwordController.text.isNotEmpty &&
                            _emailController.text.isNotEmpty
                        ? customColors.primary
                        : Colors.grey,
                    btnSHColor: Colors.transparent,
                    isEnabled: passwordsMatch &&
                        _passwordController.text.isNotEmpty &&
                        _emailController.text.isNotEmpty),
          ],
        ),
      ),
    );
  }
}
