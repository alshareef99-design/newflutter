import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';

import 'subscribe_step_two.dart';

class SubscribeSignaturePage extends StatefulWidget {
  final Plans plan;
  const SubscribeSignaturePage({super.key, required this.plan});

  @override
  State<SubscribeSignaturePage> createState() => _SubscribeSignaturePageState();
}

class _SubscribeSignaturePageState extends State<SubscribeSignaturePage> {
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 1,
    penColor: Colors.black,
    exportPenColor: Colors.black,
    exportBackgroundColor: Colors.transparent,
  );

  bool isSubmitting = false;
  bool isLoadingSignature = true;
  String? existingSignature;
  String error = "";

  @override
  void initState() {
    super.initState();
    _loadExistingSignature();
  }

  Future<void> _loadExistingSignature() async {
    try {
      final sig = await OtherApis.getUserSignature();
      setState(() {
        existingSignature = sig;
        isLoadingSignature = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoadingSignature = false;
      });
    }
  }

  Future<void> _handleSubmit() async {
    setState(() {
      isSubmitting = true;
      error = "";
    });

    try {
      String base64Signature;
      if (existingSignature != null && existingSignature!.isNotEmpty) {
        // Re-use existing signature (user chose to continue without re-signing)
        base64Signature = existingSignature!;
      } else {
        Uint8List? img = await _signatureController.toPngBytes();
        if (img == null || img.isEmpty) {
          throw AppLocalizations.of(context)!.translate('please_sign_first');
        }
        base64Signature = base64Encode(img);
        await Authorization.upsertSignature(base64Signature);
      }

      // Send OTP now
      await Authorization.sendSms({"sms_type": "verify_action"},
          withToken: true);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SubscribeStepTwo(plan: widget.plan),
        ),
      );
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    // final notiProvider = Provider.of<NotificationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('signContract')),
        backgroundColor: customColors.secondary,
      ),
      body: isLoadingSignature
          ? Center(
              child: CircularProgressIndicator(color: customColors.secondary),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (existingSignature != null &&
                      existingSignature!.isNotEmpty)
                    _existingSignaturePreview(customColors, localizations)
                  else
                    _signaturePad(customColors),
                  const SizedBox(height: 16),
                  if (error.isNotEmpty) ...[
                    Text(
                      error,
                      style: TextStyle(color: customColors.danger),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],
                  // isSubmitting
                  //     ? Center(
                  //         child: CircularProgressIndicator(
                  //           color: customColors.secondary,
                  //         ),
                  //       )
                  //     : DefaultButton(
                  //         text: localizations.translate('continue'),
                  //         btnColor: customColors.secondary,
                  //         btnSHColor: Colors.transparent,
                  //         onTap: _handleSubmit,
                  //       ),
                ],
              ),
            ),
    );
  }

  Widget _existingSignaturePreview(AppColors colors, AppLocalizations loc) {
    return Column(
      children: [
        Image.memory(_decodeSignature(existingSignature!),
            height: 250, fit: BoxFit.contain),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DefaultButton(
                text: loc.translate('use_this_signature'),
                onTap: _handleSubmit,
                btnColor: colors.secondary,
                btnSHColor: Colors.transparent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DefaultButton(
                text: loc.translate('re-signature'),
                onTap: () {
                  setState(() {
                    existingSignature = null;
                  });
                },
                btnColor: colors.danger,
                btnSHColor: Colors.transparent,
              ),
            )
          ],
        )
      ],
    );
  }

  Widget _signaturePad(AppColors colors) {
    return Column(
      children: [
        Signature(
          controller: _signatureController,
          height: 300,
          backgroundColor: Colors.grey[300]!,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DefaultButton(
                text: AppLocalizations.of(context)!.translate('clear'),
                onTap: () {
                  _signatureController.clear();
                },
                btnColor: colors.danger,
                btnSHColor: Colors.transparent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DefaultButton(
                text: AppLocalizations.of(context)!
                    .translate('completeSignature'),
                onTap: _handleSubmit,
                btnColor: colors.secondary,
                btnSHColor: Colors.transparent,
              ),
            )
          ],
        ),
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
}
