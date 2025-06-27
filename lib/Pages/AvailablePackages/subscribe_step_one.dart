import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';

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
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportBackgroundColor: Colors.transparent,
    exportPenColor: Colors.black,
  );

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    Future<Uint8List?> exportImage(BuildContext context) async {
      return await _controller.toPngBytes();
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          const Expanded(
            child: SingleChildScrollView(
              child: SizedBox(),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(0),
            padding: const EdgeInsets.all(15),
            decoration: ShapeDecoration(
              color: customColors.tertiaryBG,
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  width: 0.50,
                  color: customColors.tertiaryBG,
                ),
                borderRadius: const BorderRadius.all(
                  Radius.circular(15),
                ),
              ),
            ),
            child: Column(
              children: [
                Text(
                  "${widget.plan.name} ${localizations.translate("bundle")}",
                  style: TextStyle(
                    color: customColors.primaryText,
                    fontFamily: uiProvider.fontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  localizations.translate("yourSignature"),
                  style: TextStyle(
                    color: customColors.primaryText.withOpacity(.9),
                    fontFamily: uiProvider.fontFamily,
                    fontWeight: FontWeight.w400,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Signature(
                  key: const Key('signature'),
                  controller: _controller,
                  height: 300,
                  backgroundColor: Colors.grey[300]!,
                ),
              ],
            ),
          ),
          Row(
            children: [
              Checkbox(
                value: isAccepted,
                onChanged: (val) {
                  setState(() {
                    isAccepted = val!;
                  });
                },
              ),
              Text(
                localizations.translate("acceptTerms"),
                style: TextStyle(
                  color: customColors.primaryText,
                  fontFamily: uiProvider.fontFamily,
                ),
              ),
            ],
          ),
          Text(
            error,
            style: TextStyle(color: customColors.primary),
          ),
          DefaultButton(
            text: localizations.translate("subscribe"),
            onTap: () async {
              if (isAccepted && _controller.isNotEmpty) {
                try {
                  Uint8List img = await exportImage(context) as Uint8List;
                  String base64String = base64Encode(img);
                  var a = await Authorization.upsertSignature(base64String);
                } catch (ex) {
                  print(ex);
                }
                try {
                  var sm = await Authorization.sendSms(
                      {"sms_type": "verify_action"},
                      withToken: true);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SubscribeStepTwo(
                        plan: widget.plan,
                      ),
                    ),
                  );
                } catch (ex) {
                  setState(() {
                    error = ex.toString();
                  });
                }
              } else {
                setState(() {
                  error = localizations.translate("please_sign_and_accept");
                });
              }
            },
            isEnabled: isAccepted && _controller.isNotEmpty,
            btnColor: customColors.secondary,
            btnSHColor: Colors.transparent,
          ),
        ],
      ),
    );
  }
}
