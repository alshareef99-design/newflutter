import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lsc/Tunnels/auth.dart';
import '../Models/app_colors.dart';
import 'package:http/http.dart' as http; // For API calls

class CountdownTimer extends StatefulWidget {
  final DateTime startTime;
  final int minutes;
  final String completeText;
  final String recallID;
  final Function(dynamic) onCallback;
  final Function onTimeEnded;
  final Function(dynamic)? onRejected;

  const CountdownTimer({
    super.key,
    required this.startTime,
    required this.onTimeEnded,
    required this.minutes,
    required this.completeText,
    required this.onCallback,
    required this.recallID,
    this.onRejected,
  });

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late DateTime _endTime;
  late Duration _remainingTime;
  late Timer _timer;
  late Timer _apiPollingTimer;

  @override
  void initState() {
    super.initState();
    _initializeTimer();
    _startApiPolling();
  }

  @override
  void didUpdateWidget(CountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startTime != oldWidget.startTime ||
        widget.minutes != oldWidget.minutes) {
      _timer.cancel();
      _apiPollingTimer.cancel();
      _initializeTimer();
      _startApiPolling();
    }
  }

  void _initializeTimer() {
    _endTime = widget.startTime.add(Duration(minutes: widget.minutes));
    _updateRemainingTime();
    _startTimer();
  }

  void _updateRemainingTime() {
    final now = DateTime.now();
    setState(() {
      _remainingTime = _endTime.difference(now);
      if (_remainingTime.isNegative) {
        _remainingTime = Duration.zero;
      }
    });
  }

  void _startApiPolling() {
    _apiPollingTimer =
        Timer.periodic(const Duration(seconds: 5), (timer) async {
      print("sending call back");
      try {
        var a = await Authorization.getCallBack(widget.recallID);
        print(a);
        if (a != null &&
            (a['status'] == "REJECTED" || a['status'] == "COMPLETED")) {
          _timer.cancel();
          _apiPollingTimer.cancel();
          setState(() {
            if (a['status'] == "REJECTED") {
              if (widget.onRejected != null) {
                widget.onRejected!(a);
              }
            } else {
              widget.onCallback(a);
            }
          });
        }
      } catch (e) {
        print('API Call Failed: $e');
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _apiPollingTimer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateRemainingTime();
      if (_remainingTime.inSeconds <= 0) {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;

    int hours = _remainingTime.inHours;
    int minutes = _remainingTime.inMinutes.remainder(60);
    int seconds = _remainingTime.inSeconds.remainder(60);

    String formattedHours = hours.toString().padLeft(2, '0');
    String formattedMinutes = minutes.toString().padLeft(2, '0');
    String formattedSeconds = seconds.toString().padLeft(2, '0');

    bool isFinished = _remainingTime.inSeconds <= 0;
    if (isFinished) {
      widget.onTimeEnded();
    }
    return isFinished
        ? Text(
            widget.completeText,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: customColors.secondary,
            ),
          )
        : Text(
            hours > 0
                ? "$formattedHours:$formattedMinutes:$formattedSeconds"
                : "$formattedMinutes:$formattedSeconds",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: customColors.secondary,
            ),
          );
  }
}
