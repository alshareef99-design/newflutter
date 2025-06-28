import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/contract_data.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';

import 'subscribe_step_two.dart';

class SubscribeStepOne extends StatefulWidget {
  final Plans plan;

  const SubscribeStepOne({super.key, required this.plan});

  @override
  State<SubscribeStepOne> createState() => _SubscribeStepOneState();
}

class _SubscribeStepOneState extends State<SubscribeStepOne> {
  bool isAccepted = false;
  String error = "";
  ContractData? _contractData;
  bool _loadingContract = true;

  @override
  void initState() {
    super.initState();
    _fetchContractTemplate();
  }

  Future<void> _fetchContractTemplate() async {
    try {
      final data = await OtherApis.getContractTemplate();
      setState(() {
        _contractData = data;
        _loadingContract = false;
      });
    } catch (e) {
      setState(() {
        _loadingContract = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return _loadingContract
        ? Center(
            child: CircularProgressIndicator(color: customColors.secondary),
          )
        : Padding(
            padding: const EdgeInsets.all(16.0)
                .copyWith(bottom: MediaQuery.of(context).padding.bottom),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_contractData != null) ...[
                          Text(
                            _contractData!.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: customColors.primaryText,
                              fontFamily: uiProvider.fontFamily,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Html(data: _contractData!.contractTerms),
                        ],
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Checkbox(
                      value: isAccepted,
                      onChanged: (val) {
                        setState(() {
                          isAccepted = val ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: Text(
                        localizations.translate("acceptTerms"),
                        style: TextStyle(
                          color: customColors.primaryText,
                          fontFamily: uiProvider.fontFamily,
                        ),
                      ),
                    ),
                  ],
                ),
                if (error.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(error, style: TextStyle(color: customColors.danger)),
                ],
                const SizedBox(height: 8),
                DefaultButton(
                  text: localizations.translate("subscribe"),
                  onTap: () async {
                    if (!isAccepted) {
                      setState(() {
                        error =
                            localizations.translate("please_sign_and_accept");
                      });
                      return;
                    }

                    setState(() => error = "");
                    try {
                      await Authorization.sendSms({"sms_type": "verify_action"},
                          withToken: true);
                      if (!mounted) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SubscribeStepTwo(plan: widget.plan),
                        ),
                      );
                    } catch (e) {
                      setState(() => error = e.toString());
                    }
                  },
                  isEnabled: isAccepted,
                  btnColor: customColors.secondary,
                  btnSHColor: Colors.transparent,
                ),
              ],
            ),
          );
  }
}
