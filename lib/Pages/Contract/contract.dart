import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/contract_data.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart' as custom_btn;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signature/signature.dart';
import 'package:lsc/Pages/AvailablePackages/available_packages.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Fragments/main_fragment.dart';

class MyContractPage extends StatefulWidget {
  final AdvancedDrawerController controller;
  const MyContractPage({super.key, required this.controller});

  @override
  State<MyContractPage> createState() => _MyContractPageState();
}

class _MyContractPageState extends State<MyContractPage> {
  bool isLoading = true;
  bool isSigning = false;
  ContractData? contractData;
  String? signedSignature;
  SubscriptionPlan? subscription;
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportPenColor: Colors.black,
    exportBackgroundColor: Colors.transparent,
  );

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      final results = await Future.wait([
        OtherApis.getContractTemplate(),
        OtherApis.getUserSignature(),
        Authorization.getLoggedUserSubscription(token),
      ]);
      setState(() {
        contractData = results[0] as ContractData;
        signedSignature = results[1] as String?;
        subscription = results[2] as SubscriptionPlan?;
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<Uint8List?> _exportSignature() async {
    return await _signatureController.toPngBytes();
  }

  Future<void> _saveSignature() async {
    try {
      Uint8List img = (await _exportSignature())!;
      String base64String = base64Encode(img);
      await Authorization.upsertSignature(base64String);
      setState(() {
        signedSignature = base64String;
        isSigning = false;
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider = Provider.of<PermissionsProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    final isAR = uiProvider.isAr;

    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: customColors.primaryText,
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Directionality(
              textDirection: isAR ? TextDirection.ltr : TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 50, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        widget.controller.showDrawer();
                      },
                      icon: ValueListenableBuilder<AdvancedDrawerValue>(
                        valueListenable: widget.controller,
                        builder: (_, value, __) {
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Semantics(
                              label: 'Menu',
                              onTapHint: 'expand drawer',
                              child: Icon(
                                value.visible ? Icons.clear : Icons.menu,
                                key: ValueKey<bool>(value.visible),
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        localizations.translate('my-contract'),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontFamily: 'santo',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(0),
                padding: const EdgeInsets.only(bottom: 5, right: 16, left: 16),
                decoration: ShapeDecoration(
                  color: customColors.primaryH,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(width: 0.50, color: Color(0xFF344054)),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15)),
                  ),
                ),
                child: _buildBody(context, customColors, localizations,
                    userProvider, uiProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context,
      AppColors customColors,
      AppLocalizations localizations,
      PermissionsProvider userProvider,
      UiProvider uiProvider) {
    if (isSigning) {
      return Column(
        children: [
          Signature(
            controller: _signatureController,
            height: 300,
            backgroundColor: Colors.grey[300]!,
          ),
          Row(
            children: [
              Expanded(
                child: custom_btn.DefaultButton(
                  text: localizations.translate('completeSignature'),
                  onTap: _saveSignature,
                  btnColor: customColors.secondary,
                  btnSHColor: Colors.transparent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: custom_btn.DefaultButton(
                  text: localizations.translate('clear'),
                  onTap: () {
                    _signatureController.clear();
                  },
                  btnColor: customColors.danger,
                  btnSHColor: Colors.transparent,
                ),
              ),
            ],
          )
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // const SizedBox(height: 10),
          // Center(
          //   child: Text(
          //     contractData?.title ?? '',
          //     style: TextStyle(
          //       color: customColors.primaryText,
          //       fontSize: 22,
          //       fontWeight: FontWeight.bold,
          //       decoration: TextDecoration.underline,
          //       decorationStyle: TextDecorationStyle.double,
          //     ),
          //   ),
          // ),
          // const SizedBox(height: 10),
          if (contractData?.contractTerms != null)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Html(
                data: contractData!.contractTerms,
                style: {
                  "body": Style(
                    color: customColors.primaryText,
                    fontSize: FontSize(14),
                  ),
                },
              ),
            ),
          const SizedBox(height: 20),
          _signaturesSection(customColors, localizations, userProvider),
        ],
      ),
    );
  }

  Widget _signaturesSection(AppColors customColors,
      AppLocalizations localizations, PermissionsProvider userProvider) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final children = <Widget>[
      // Company Signature Box
      if (contractData?.companySignature.isNotEmpty == true)
        Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: customColors.secondaryBG),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                localizations.translate('contractSignature'),
                style: TextStyle(
                    color: customColors.primaryText,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _companySignatureWidget(),
            ],
          ),
        ),
      // User Signature / Sign box
      Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: customColors.secondaryBG),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _clientInfo(localizations, customColors, userProvider),
            const SizedBox(height: 10),
            Text(
              localizations.translate('signContract'),
              style: TextStyle(
                  color: customColors.primaryText, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            signedSignature != null && signedSignature!.isNotEmpty
                ? Column(
                    children: [
                      Image.memory(
                        _decodeSignature(signedSignature!),
                        height: 200,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      custom_btn.DefaultButton(
                        text: localizations.translate('re-signature'),
                        onTap: () {
                          setState(() {
                            isSigning = true;
                            _signatureController.clear();
                          });
                        },
                        btnColor: customColors.secondary,
                        btnSHColor: Colors.transparent,
                      ),
                    ],
                  )
                : custom_btn.DefaultButton(
                    text: localizations.translate('signContract'),
                    onTap: () async {
                      if (subscription == null) {
                        // User is not subscribed, show custom alert dialog
                        showDialog(
                          context: context,
                          builder: (ctx) => CustomAlertDialog(
                            title: localizations.translate("signContract"),
                            description: localizations
                                .translate("you_must_subscribe_first"),
                            backColor: customColors.secondaryBG,
                            height: 180,
                            confirmText:
                                localizations.translate("browse_packages"),
                            submitColor: customColors.primary,
                            textColor: customColors.primaryText,
                            pop: false,
                            onConfirm: () {
                              // 1. Close the alert dialog
                              Navigator.of(ctx, rootNavigator: true).pop();
                              // 2. Navigate to the Available Packages tab in MainFragment
                              Navigator.of(ctx, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const MainFragment(indexToStart: 8),
                                ),
                              );
                            },
                          ),
                        );
                        return;
                      }
                      setState(() {
                        isSigning = true;
                      });
                    },
                    btnColor: customColors.secondary,
                    btnSHColor: Colors.transparent,
                  ),
          ],
        ),
      ),
    ];

    return isSmallScreen ? Column(children: children) : Row(children: children);
  }

  Widget _clientInfo(AppLocalizations localizations, AppColors customColors,
      PermissionsProvider userProvider) {
    final user = userProvider.currentUser;
    final plan = subscription;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${localizations.translate('clientName')} ${user?.fullName ?? ''}.",
          style: TextStyle(color: customColors.primaryText),
        ),
        Text(
          "${localizations.translate('identityID')} ${user?.customIdNumber ?? ''}.",
          style: TextStyle(color: customColors.primaryText),
        ),
        if (plan != null) ...[
          Text(
            "${localizations.translate('subStratDate')} ${plan.invoiceStartDate.toLocal().toString().split(' ').first}.",
            style: TextStyle(color: customColors.primaryText),
          ),
          Text(
            "${localizations.translate('subEndDate')} ${plan.invoiceEndDate.toLocal().toString().split(' ').first}.",
            style: TextStyle(color: customColors.primaryText),
          ),
        ]
      ],
    );
  }

  Uint8List _decodeSignature(String data) {
    final cleaned = data.contains(',') ? data.split(',').last : data;
    try {
      return base64Decode(cleaned);
    } catch (_) {
      return Uint8List(0);
    }
  }

  Widget _companySignatureWidget() {
    final colors = Theme.of(context).extension<AppColors>()!;
    final loc = AppLocalizations.of(context)!;

    if (contractData?.companySignature.startsWith('data:') == true) {
      // Render base64 image (strip HTML img if provided as tag)
      final cleaned = contractData!.companySignature.contains(',')
          ? contractData!.companySignature.split(',').last
          : contractData!.companySignature;
      try {
        final bytes = base64Decode(cleaned);
        return Image.memory(bytes, height: 200, fit: BoxFit.contain);
      } catch (_) {
        return Text(loc.translate('invalidImage'),
            style: TextStyle(color: colors.primaryText));
      }
    } else if (contractData?.companySignature.isNotEmpty == true) {
      return Image.network(
        contractData!.companySignature,
        height: 200,
        fit: BoxFit.contain,
      );
    } else {
      return Text(
        loc.translate('noCompanySignature'),
        style: TextStyle(color: colors.primaryText),
      );
    }
  }
}
