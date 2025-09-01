import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Providers/meeting_provider.dart';
import 'livekit_call_page.dart';

class MeetingPage extends StatefulWidget {
  final String? roomUrl;
  final String? token;

  const MeetingPage({
    super.key,
     this.roomUrl,
     this.token,
  });

  @override
  State<MeetingPage> createState() => _MeetingPageState();
}

class _MeetingPageState extends State<MeetingPage> {
  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingProvider>(
      builder: (context, meetingProvider, child) {
        return LiveKitCallPage(
          roomUrl: widget.roomUrl,
          token: widget.token,
        );
      },
    );
  }
}
