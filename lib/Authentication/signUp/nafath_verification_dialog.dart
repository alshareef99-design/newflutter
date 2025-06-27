import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';

class NafathVerificationDialog extends StatefulWidget {
  final String nationalId;
  final Function(String requestId) onSuccess;

  const NafathVerificationDialog(
      {super.key, required this.nationalId, required this.onSuccess});

  @override
  _NafathVerificationDialogState createState() =>
      _NafathVerificationDialogState();
}

class _NafathVerificationDialogState extends State<NafathVerificationDialog> {
  String? _nafathNumber;
  String? _requestId;
  Timer? _pollingTimer;
  String _statusMessage = "Requesting verification...";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initiateNafathVerification();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _initiateNafathVerification() async {
    try {
      final response =
          await Authorization.requestNafathVerification(widget.nationalId);
      setState(() {
        _requestId = response['request_id'];
        _nafathNumber = response['random'];
        _statusMessage =
            "Please open the Nafath app and approve the request with this number:";
        _isLoading = false;
      });
      _startPolling();
    } catch (e) {
      setState(() {
        _statusMessage = "Failed to initiate verification: $e";
        _isLoading = false;
      });
    }
  }

  void _startPolling() {
    if (_requestId == null) return;

    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      try {
        final result = await Authorization.getNafathData(_requestId!);
        if (result['success'] == true) {
          timer.cancel();
          widget.onSuccess(_requestId!);
          Navigator.pop(context);
        }
        // Otherwise, keep polling. You might want to add a timeout mechanism.
      } catch (e) {
        // Handle polling errors if necessary, maybe stop polling after too many failures
        print("Polling error: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return AlertDialog(
      title: Text(localizations.translate('nafath-verification')),
      content: SizedBox(
        height: 150,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_statusMessage, textAlign: TextAlign.center),
                  if (_nafathNumber != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Text(
                        _nafathNumber!,
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4),
                      ),
                    ),
                  if (_pollingTimer?.isActive == true)
                    const CircularProgressIndicator(),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _pollingTimer?.cancel();
            Navigator.pop(context);
          },
          child: Text(localizations.translate('cancel')),
        ),
      ],
    );
  }
}
