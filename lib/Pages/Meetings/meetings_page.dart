import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:intl/intl.dart' as intl;
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/meeting.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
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
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,
        ),
        child: Column(
          children: [
            Directionality(
              textDirection:
                  uiProvider.isAr ? TextDirection.ltr : TextDirection.rtl,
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
                        localizations.translate('meetings'),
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
                padding: const EdgeInsets.only(bottom: 5),
                decoration: ShapeDecoration(
                  color: customColors.primaryH,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(width: 0.50, color: Color(0x14344054)),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15)),
                  ),
                ),
                child: FutureBuilder<List<Meeting>>(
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
                        final String fallbackUrl =
                            'https://portal.lsc-sa.net/dashboard/rooms/${meeting.name}';
                        final String joinUrl = (meeting.joinUrl == null ||
                                meeting.joinUrl!.isEmpty)
                            ? fallbackUrl
                            : meeting.joinUrl!;
                        const hasJoin = true; // we always have a URL now

                        return GestureDetector(
                          onTap: () => _joinMeeting(meeting),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: getCardGradient(context),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 8.0),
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
                                    text:
                                        localizations.translate("join_meeting"),
                                    onTap: () => _joinMeeting(meeting),
                                    btnColor: customColors.success,
                                    btnSHColor: Colors.transparent,
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}
