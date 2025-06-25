import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscribeStepTwo extends StatefulWidget {
  final String otp;
  final String PlanName;

  const SubscribeStepTwo(
      {super.key, required this.otp, required this.PlanName});

  @override
  State<SubscribeStepTwo> createState() => _SubscribeStepTwoState();
}

class _SubscribeStepTwoState extends State<SubscribeStepTwo> {
  final TextEditingController _otpController = TextEditingController();
  String error = "";
  bool isLoading = false;

  bool resended = false;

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

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 40,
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
                  btnSHColor: Colors.transparent,
                  onTap: () async {
                    setState(() {
                      isLoading = true;
                      error = "";
                    });
                    try {
                      var SalesInvoice =await Authorization.upsertSubscription(
                          {"plan_name": widget.PlanName, "promo_code": ""});
                      var payment = await Authorization.upsertSubscriptionPayment(SalesInvoice);
                       launchUrl(Uri.parse(payment));
                      Navigator.of(context).pop();
                      // userProvider.logout();
                    } catch (ex) {
                      print(ex);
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
              ? const SizedBox()
              : resended
                  ? const SizedBox()
                  : GestureDetector(
                      onTap: () async {
                        try {
                          var sm = await Authorization.sendSms(
                              {"sms_type": "verify_action"},
                              withToken: true);
                          setState(() {
                            resended = true;
                          });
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
        ],
      ),
    );
  }
}
