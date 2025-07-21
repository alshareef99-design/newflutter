import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/contract_data.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Models/terms_data.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';

import 'subscribe_signature_page.dart';
import 'subscribe_step_two.dart';

class SubscribeStepOne extends StatefulWidget {
  final Plans plan;

  const SubscribeStepOne({super.key, required this.plan});

  @override
  State<SubscribeStepOne> createState() => _SubscribeStepOneState();
}

class _SubscribeStepOneState extends State<SubscribeStepOne> {
  bool isAccepted = false;
  bool isNotTakamulClient = false;
  bool isRiyadhOnly = false;
  bool isNoPreviousCase = false;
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

  // Show Terms Bottom Sheet
  void _showTermsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return const _TermsSheet();
      },
    );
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
                          // Text(
                          //   _contractData!.title,
                          //   textAlign: TextAlign.center,
                          //   style: TextStyle(
                          //     color: customColors.primaryText,
                          //     fontFamily: uiProvider.fontFamily,
                          //     fontSize: 20,
                          //     fontWeight: FontWeight.w600,
                          //   ),
                          // ),
                          // const SizedBox(height: 12),
                          Html(data: _contractData!.contractTerms),
                        ],
                      ],
                    ),
                  ),
                ),
                // Primary terms acceptance checkbox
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
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            localizations.translate("acceptTerms"),
                            style: TextStyle(
                              color: customColors.primaryText,
                              fontFamily: uiProvider.fontFamily,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => _showTermsBottomSheet(context),
                            child: Text(
                              localizations.translate("terms and conditions"),
                              style: TextStyle(
                                color: customColors.secondary,
                                fontFamily: uiProvider.fontFamily,
                                decoration: TextDecoration.underline,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ليس من عملاء تكامل
                Row(
                  children: [
                    Checkbox(
                      value: isNotTakamulClient,
                      onChanged: (val) {
                        setState(() {
                          isNotTakamulClient = val ?? false;
                        });
                      },
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        " ليس من عملاء شركة تكامل للمحاماة والاستشارات القانونية",
                        style: TextStyle(
                          fontSize: 13,
                          color: customColors.primaryText,
                          fontFamily: uiProvider.fontFamily,
                        ),
                      ),
                    ),
                  ],
                ),

                // لقضايا في الرياض فقط
                Row(
                  children: [
                    Checkbox(
                      value: isRiyadhOnly,
                      onChanged: (val) {
                        setState(() {
                          isRiyadhOnly = val ?? false;
                        });
                      },
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        "القضايا في الرياض فقط",
                        style: TextStyle(
                          fontSize: 13,
                          color: customColors.primaryText,
                          fontFamily: uiProvider.fontFamily,
                        ),
                      ),
                    ),
                  ],
                ),

                // لن نخدمه في اي قضية تسبق تاريخ الاشتراك
                Row(
                  children: [
                    Checkbox(
                      value: isNoPreviousCase,
                      onChanged: (val) {
                        setState(() {
                          isNoPreviousCase = val ?? false;
                        });
                      },
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        "لن نخدمه في اي قضية تسبق تاريخ الاشتراك",
                        style: TextStyle(
                          fontSize: 13,
                          color: customColors.primaryText,
                          fontFamily: uiProvider.fontFamily,
                        ),
                        textAlign: TextAlign.start,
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
                    final allAccepted = isAccepted &&
                        isNotTakamulClient &&
                        isRiyadhOnly &&
                        isNoPreviousCase;

                    if (!allAccepted) {
                      setState(() {
                        error =
                            localizations.translate("please_sign_and_accept");
                      });
                      return;
                    }

                    setState(() => error = "");
                    try {
                      if (!mounted) return;
                      // Send OTP now
                      await Authorization.sendSms({"sms_type": "verify_action"},
                          withToken: true);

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
                  isEnabled: isAccepted &&
                      isNotTakamulClient &&
                      isRiyadhOnly &&
                      isNoPreviousCase,
                  btnColor: customColors.secondary,
                  btnSHColor: Colors.transparent,
                ),
              ],
            ),
          );
  }
}

// Bottom sheet widget to show terms of use
class _TermsSheet extends StatefulWidget {
  const _TermsSheet({super.key});

  @override
  State<_TermsSheet> createState() => _TermsSheetState();
}

class _TermsSheetState extends State<_TermsSheet> {
  bool _loading = true;
  TermsData? _termsData;
  String _error = "";

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  Future<void> _loadTerms() async {
    try {
      final data = await OtherApis.getTerms('terms_of_use');
      setState(() {
        _termsData = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: customColors.primaryH,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: _loading
          ? Center(
              child: CircularProgressIndicator(color: customColors.secondary),
            )
          : _error.isNotEmpty
              ? Center(
                  child: Text(
                    _error,
                    style: TextStyle(color: customColors.danger),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Text(
                      //   _termsData?.title ?? '',
                      //   textAlign: TextAlign.center,
                      //   style: TextStyle(
                      //     fontSize: 18,
                      //     fontWeight: FontWeight.w600,
                      //     color: customColors.primaryText,
                      //     fontFamily: uiProvider.fontFamily,
                      //   ),
                      // ),
                      // const SizedBox(height: 12),
                      Html(
                        data: _termsData?.termText ?? '',
                        style: {
                          "body": Style(
                            color: customColors.primaryText,
                            fontSize: FontSize(14),
                          ),
                        },
                      ),
                    ],
                  ),
                ),
    );
  }
}
