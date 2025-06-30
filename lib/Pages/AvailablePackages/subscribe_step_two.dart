import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';
import 'payment_webview_page.dart';
import 'available_packages.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SubscribeStepTwo extends StatefulWidget {
  final Plans plan;

  const SubscribeStepTwo({super.key, required this.plan});

  @override
  State<SubscribeStepTwo> createState() => _SubscribeStepTwoState();
}

class _SubscribeStepTwoState extends State<SubscribeStepTwo> {
  final TextEditingController _otpController = TextEditingController();
  String error = "";
  bool isLoading = false;
  bool isResending = false;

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

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('verify_subscription')),
        backgroundColor: customColors.secondary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localizations.translate('enter_otp_sent_to_phone'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: customColors.primaryText),
            ),
            const SizedBox(height: 20),
            TextFieldWithoutIcon(
              text: localizations.translate('otp'),
              numbersOnly: true,
              controller: _otpController,
              onTextChange: (value) {},
            ),
            if (error.isNotEmpty) ...[
              const SizedBox(height: 15),
              Text(
                error,
                style: TextStyle(color: customColors.danger),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 20),
            isLoading
                ? Center(
                    child: CircularProgressIndicator(
                    color: customColors.secondary,
                  ))
                : DefaultButton(
                    text: localizations.translate('verify_and_pay'),
                    btnColor: customColors.secondary,
                    btnSHColor: Colors.transparent,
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
                        // 1. Validate OTP
                        await Authorization.validateOTP(
                            {'otp': _otpController.text},
                            withToken: true);

                        //map arabic plan name to english
                        String planName = widget.plan.planName;
                        if (planName == "الذهبية") {
                          planName = "Golden";
                        } else if (planName == "الفضية") {
                          planName = "Silver";
                        } else if (planName == "البرونزية") {
                          planName = "Bronze";
                        }

                        // 2. Create Subscription Invoice
                        final salesInvoice =
                            await Authorization.upsertSubscription({
                          "plan_name": planName,
                          "promo_code": "" // Future placeholder for promo codes
                        });

                        // 3. Create Payment Entry from Invoice
                        final paymentUrl =
                            await Authorization.upsertSubscriptionPayment(
                                salesInvoice);

                        // 4. Open in-app WebView to track payment completion
                        if (!mounted) return;
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PaymentWebViewPage(paymentUrl: paymentUrl),
                          ),
                        );

                        if (result == true) {
                          // Refresh subscriptions on packages page
                          AvailablePackages.refreshPackages();

                          Fluttertoast.showToast(
                              msg: localizations.translate('payment_complete'));

                          // Close current flow up to the packages list
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        }
                      } catch (ex) {
                        setState(() {
                          error = ex.toString();
                        });
                      } finally {
                        setState(() {
                          isLoading = false;
                        });
                      }
                    },
                  ),
            const SizedBox(height: 20),
            if (!isLoading)
              TextButton(
                onPressed: isResending
                    ? null
                    : () async {
                        setState(() => isResending = true);
                        try {
                          await Authorization.sendSms(
                              {"sms_type": "verify_action"},
                              withToken: true);
                          // Optional: show a snackbar confirming OTP has been resent
                        } catch (ex) {
                          setState(() {
                            error = ex.toString();
                          });
                        } finally {
                          // Add a small delay before the user can resend again
                          Future.delayed(const Duration(seconds: 10),
                              () => setState(() => isResending = false));
                        }
                      },
                child: Text(
                  isResending
                      ? localizations.translate("sending_otp")
                      : localizations.translate("resendOtp"),
                  style: TextStyle(
                    color: customColors.secondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
