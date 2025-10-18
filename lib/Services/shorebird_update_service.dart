import 'package:flutter/material.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'dart:io';

class ShorebirdUpdateService {
  static final ShorebirdUpdateService _instance =
      ShorebirdUpdateService._internal();
  factory ShorebirdUpdateService() => _instance;

  ShorebirdUpdateService._internal();

  final ShorebirdUpdater _updater = ShorebirdUpdater();
  // Nullable so we can safely attempt initialization multiple times
  bool? _isUpdaterAvailable;
  var _currentTrack = UpdateTrack.stable;
  var _isCheckingForUpdates = false;
  Patch? _currentPatch;

  bool get isUpdaterAvailable => _isUpdaterAvailable ?? false;
  bool get isCheckingForUpdates => _isCheckingForUpdates;
  Patch? get currentPatch => _currentPatch;
  UpdateTrack get currentTrack => _currentTrack;

  set currentTrack(UpdateTrack track) => _currentTrack = track;

  Future<void> initialize() async {
    // Check whether Shorebird is available. This may throw on unsupported
    // platforms (e.g. web), so guard it and avoid reassigning the flag if
    // initialize() is called multiple times.
    try {
      _isUpdaterAvailable ??= _updater.isAvailable;
    } catch (error) {
      // If an error occurs, treat Shorebird as unavailable and log the error.
      _isUpdaterAvailable ??= false;
      debugPrint('Shorebird availability check failed: $error');
      return;
    }

    // Read the current patch (if there is one.)
    // `currentPatch` will be `null` if no patch is installed.
    try {
      _currentPatch = await _updater.readCurrentPatch();
    } catch (error) {
      // If an error occurs, we log it for now.
      debugPrint('Error reading current patch: $error');
    }
  }

  Future<UpdateStatus> checkForUpdate() async {
    if (_isCheckingForUpdates) return UpdateStatus.unavailable;

    try {
      _isCheckingForUpdates = true;
      // Check if there's an update available.
      final status = await _updater.checkForUpdate(track: _currentTrack);
      debugPrint('Shorebird checkForUpdate status: $status');
      return status;
    } catch (error) {
      // If an error occurs, we log it for now.
      debugPrint('Error checking for update: $error');
      return UpdateStatus.unavailable;
    } finally {
      _isCheckingForUpdates = false;
    }
  }

  Future<bool> downloadUpdate() async {
    try {
      // Perform the update (e.g download the latest patch on [_currentTrack]).
      // Note that [track] is optional. Not passing it will default to the
      // stable track.
      await _updater.update(track: _currentTrack);
      return true;
    } on UpdateException catch (error) {
      // If an error occurs, we log it for now.
      debugPrint('Error downloading update: $error');
      return false;
    } catch (error) {
      debugPrint('Unexpected error downloading update: $error');
      return false;
    }
  }

  Future<void> restartApp() async {
    try {
      // For Shorebird, restart is typically handled by the platform
      // Use exit(0) to restart the app
      exit(0);
    } catch (e) {
      print('Error restarting app: $e');
    }
  }

  Future<bool> isUpdateDownloaded() async {
    try {
      // Check if update is ready to install by checking the status
      final status = await _updater.checkForUpdate(track: _currentTrack);
      return status == UpdateStatus.restartRequired;
    } catch (e) {
      print('Error checking if update is downloaded: $e');
      return false;
    }
  }
}

class UpdateDialog extends StatelessWidget {
  final VoidCallback onUpdatePressed;
  final VoidCallback onLaterPressed;

  const UpdateDialog({
    super.key,
    required this.onUpdatePressed,
    required this.onLaterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final localizations =
        AppLocalizations.of(context) ?? AppLocalizations(Locale('en'));

    return AlertDialog(
      title: Text(localizations.translate('updateAvailable')),
      content: Text(localizations.translate('updateAvailableDesc')),
      actions: [
        TextButton(
          onPressed: onLaterPressed,
          child: Text(localizations.translate('later')),
        ),
        ElevatedButton(
          onPressed: onUpdatePressed,
          child: Text(localizations.translate('updateNow')),
        ),
      ],
    );
  }
}

class UpdatingDialog extends StatelessWidget {
  const UpdatingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations =
        AppLocalizations.of(context) ?? AppLocalizations(Locale('en'));

    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(localizations.translate('updating')),
        ],
      ),
    );
  }
}

class RestartDialog extends StatelessWidget {
  final VoidCallback onRestartPressed;

  const RestartDialog({
    super.key,
    required this.onRestartPressed,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context) ?? AppLocalizations(Locale('en'));

    return AlertDialog(
      title: Text(localizations.translate('updateComplete')),
      content: Text(localizations.translate('restartRequired')),
      actions: [
        ElevatedButton(
          onPressed: onRestartPressed,
          child: Text(localizations.translate('restartNow')),
        ),
      ],
    );
  }
}
