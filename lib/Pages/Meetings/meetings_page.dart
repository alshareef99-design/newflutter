import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/meeting.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class MeetingsPage extends StatefulWidget {
  const MeetingsPage({super.key});

  @override
  _MeetingsPageState createState() => _MeetingsPageState();
}

class _MeetingsPageState extends State<MeetingsPage> {
  late Future<List<Meeting>> _meetingsFuture;

  @override
  void initState() {
    super.initState();
    _meetingsFuture = _fetchMeetings();
  }

  Future<List<Meeting>> _fetchMeetings() {
    return OtherApis.getMeetings();
  }

  void _joinMeeting(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch meeting link: $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate("meetings")),
        backgroundColor: customColors.secondary,
      ),
      body: FutureBuilder<List<Meeting>>(
        future: _meetingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    '${localizations.translate("globalError")}: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
                child: Text(localizations.translate("no_meetings_scheduled")));
          }

          final meetings = snapshot.data!;
          return ListView.builder(
            itemCount: meetings.length,
            itemBuilder: (context, index) {
              final meeting = meetings[index];
              final startTime = DateTime.parse(meeting.startTime);
              final formattedDate =
                  DateFormat('EEE, MMM d, yyyy').format(startTime);
              final formattedTime = DateFormat('h:mm a').format(startTime);

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meeting.subject,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: customColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$formattedDate at $formattedTime',
                        style: TextStyle(
                          fontSize: 15,
                          color: customColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DefaultButton(
                        text: localizations.translate("join_meeting"),
                        onTap: () => _joinMeeting(meeting.joinUrl),
                        btnColor: customColors.success,
                        btnSHColor: Colors.transparent,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
