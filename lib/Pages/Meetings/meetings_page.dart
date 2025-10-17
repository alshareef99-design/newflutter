import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:intl/intl.dart' as intl;
import 'package:lsc/Constants/api_config.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/meeting.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/global_container.dart';
import 'package:lsc/Widgets/icon_view.dart';
import 'package:lsc/Widgets/unsubsicribe_view.dart';
import 'package:provider/provider.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'meeting_pre_join_page.dart';

class MeetingsPage extends StatefulWidget {
  final AdvancedDrawerController controller;
  const MeetingsPage({super.key, required this.controller});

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

  void _joinMeeting(Meeting meeting) {
    // Navigate to pre-join page (following React app flow)
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MeetingPreJoinPage(meeting: meeting),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CustomAppBar(title: 'meetings'.tr,),
      body: GlobalContainer(
        withColor: false,
        child:/* !userL.isSubscribed?const Padding(
          padding: EdgeInsets.all(10),
          child: UnsubscribeView(),
        ) : */FutureBuilder<List<Meeting>>(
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
                  child: Text(localizations
                      .translate("no_meetings_scheduled")));
            }

            final meetings = snapshot.data!;
            return ListView.builder(
              padding: EdgeInsets.symmetric(vertical: 15),
              itemCount: meetings.length,
              itemBuilder: (context, index) {
                final meeting = meetings[index];
                final startTime = DateTime.parse(meeting.startTime);
                final formattedDate =
                    intl.DateFormat('EEE, MMM d, yyyy')
                        .format(startTime);
                final formattedTime =
                    intl.DateFormat('h:mm a').format(startTime);

                // API may not return an explicit join_url; fall back to dashboard route
                final String fallbackUrl = ApiConfig.portalRoomUrl(meeting.name);
                final String joinUrl = (meeting.joinUrl == null ||
                        meeting.joinUrl!.isEmpty)
                    ? fallbackUrl
                    : meeting.joinUrl!;
                const hasJoin = true; // we always have a URL now

                return GestureDetector(
                  onTap: () => _joinMeeting(meeting),
                  child: Container(
                    decoration: BoxDecoration(

                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: BorderDirectional(
                        start: BorderSide(color: customColors.secondary,width: 15),
                      )
                    ),
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  meeting.subject,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                    color: customColors.primaryText,
                                  ),
                                ),
                              ),
                              DefaultButton(
                                text:
                                localizations.translate("join_meeting"),
                                isExpanded: false,
                                onTap: () => _joinMeeting(meeting),
                                btnColor: customColors.secondary,
                                btnSHColor: Colors.transparent,
                                textSize: 14,btnHeight: 33,
                              ),


                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              IconView(icon:Icons.calendar_month_outlined,color: customColors.primary,),
                              SizedBox(width: 5,),
                              Expanded(
                                child: Text(
                                  '$formattedDate at $formattedTime',
                                  style: TextStyle(
                                    fontSize: 15,

                                    color: customColors.secondaryText,

                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
