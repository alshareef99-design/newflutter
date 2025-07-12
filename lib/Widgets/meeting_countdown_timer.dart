import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';

class MeetingCountdownTimer extends StatefulWidget {
  final int secondsRemaining;
  final Function? onTimeEnded;
  final String meetingStart;
  final String? meetingTerms;

  const MeetingCountdownTimer({
    super.key,
    required this.secondsRemaining,
    this.onTimeEnded,
    required this.meetingStart,
    this.meetingTerms,
  });

  @override
  State<MeetingCountdownTimer> createState() => _MeetingCountdownTimerState();
}

class _MeetingCountdownTimerState extends State<MeetingCountdownTimer> {
  late int _remainingSeconds;
  late Timer _timer;
  late DateTime _meetingStartTime;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.secondsRemaining;
    _meetingStartTime = DateTime.parse(widget.meetingStart);
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds <= 0) {
          timer.cancel();
          if (widget.onTimeEnded != null) {
            widget.onTimeEnded!();
          }
        } else {
          _remainingSeconds--;
        }
      });
    });
  }

  String _formatTime(int seconds) {
    // Calculate total days, hours, minutes, seconds
    final days = seconds ~/ (24 * 3600);
    final hours = (seconds % (24 * 3600)) ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    // For display, include days in hours if needed
    final totalHours = days * 24 + hours;

    // Format as HH:MM:SS
    return '${totalHours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    final formattedDate = _meetingStartTime.toLocal().toString().split(' ')[0];
    final formattedTime =
        _meetingStartTime.toLocal().toString().split(' ')[1].substring(0, 5);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.timer_outlined,
          size: 80,
          color: customColors.secondary,
        ),
        const SizedBox(height: 24),
        Text(
          localizations.translate('meeting_upcoming'),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: customColors.primaryText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          '${localizations.translate('scheduled_for')} $formattedDate ${localizations.translate('at')} $formattedTime',
          style: TextStyle(
            fontSize: 16,
            color: customColors.secondaryText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Text(
          localizations.translate('time_remaining'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: customColors.primaryText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: customColors.secondary.withOpacity(0.1),
          ),
          child: Text(
            _formatTime(_remainingSeconds),
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: customColors.secondary,
              letterSpacing: 2.0,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        if (widget.meetingTerms != null && widget.meetingTerms!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Column(
              children: [
                Text(
                  localizations.translate('meeting_terms'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: customColors.primaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: customColors.primaryBG,
                  ),
                  child: Text(
                    widget.meetingTerms!,
                    style: TextStyle(
                      fontSize: 14,
                      color: customColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
