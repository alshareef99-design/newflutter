import 'package:flutter/material.dart';
import 'package:lsc/Models/meeting.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:provider/provider.dart';
import 'package:lsc/Widgets/meeting_countdown_timer.dart';
import 'livekit_call_page.dart';
import 'package:lsc/Tunnels/other_apis.dart';

class MeetingPreJoinPage extends StatefulWidget {
  final Meeting meeting;
  const MeetingPreJoinPage({super.key, required this.meeting});

  @override
  State<MeetingPreJoinPage> createState() => _MeetingPreJoinPageState();
}

class _MeetingPreJoinPageState extends State<MeetingPreJoinPage> {
  bool _isCameraEnabled = true;
  bool _isMicrophoneEnabled = true;
  bool _isLoading = false;
  bool _isUpcoming = false;
  Map<String, dynamic>? _upcomingMeetingData;

  @override
  void initState() {
    super.initState();
    _checkMeetingStatus();
  }

  Future<void> _checkMeetingStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await OtherApis.getMeetingToken(widget.meeting.name);

      if (result['status'] == 'upcoming') {
        setState(() {
          _isUpcoming = true;
          _upcomingMeetingData = result;
          _isLoading = false;
        });
      } else {
        // Meeting is ready to join, keep _isUpcoming as false
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error checking meeting status: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to check meeting status: $e'),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _joinMeeting() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Ask backend for LiveKit token & room URL (native flow)
      final tokenResult = await OtherApis.getMeetingToken(widget.meeting.name);

      // If meeting is upcoming, update UI to show countdown
      if (tokenResult['status'] == 'upcoming') {
        setState(() {
          _isUpcoming = true;
          _upcomingMeetingData = tokenResult;
          _isLoading = false;
        });
        return;
      }

      final String roomUrl = tokenResult['roomUrl']!;
      final String token = tokenResult['token']!;

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LiveKitCallPage(
            roomUrl: roomUrl,
            token: token,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error joining meeting: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join meeting: $e'),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showJoinConfirmation() {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: customColors.primaryBG,
        title: Text(
          localizations.translate('join_meeting'),
          style: TextStyle(color: customColors.primaryText),
        ),
        content: Text(
          '${localizations.translate("ready_to_join")} "${widget.meeting.subject}"?',
          style: TextStyle(color: customColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              localizations.translate('cancel'),
              style: TextStyle(color: customColors.secondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: customColors.success,
            ),
            onPressed: () {
              Navigator.of(context).pop();
              _joinMeeting();
            },
            child: Text(localizations.translate('join')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;
    final bool isAr = uiProvider.isAr;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,
        ),
        child: Column(
          children: [
            // App bar with back button and title
            Container(
              padding: const EdgeInsets.only(
                  left: 15, right: 15, top: 50, bottom: 15),
              child: Directionality(
                textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        localizations.translate('join_meeting'),
                        textAlign: isAr ? TextAlign.right : TextAlign.left,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Main content area with rounded top corners
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(0),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: ShapeDecoration(
                  color: customColors.primaryH,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(width: 0.50, color: Color(0x14344054)),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                ),
                child: Directionality(
                  textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _isUpcoming
                          ? _buildUpcomingMeetingView()
                          : _buildPreJoinView(customColors, localizations),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingMeetingView() {
    if (_upcomingMeetingData == null) {
      return const Center(child: Text('Meeting data not available'));
    }

    return Center(
      child: SingleChildScrollView(
        child: MeetingCountdownTimer(
          secondsRemaining: _upcomingMeetingData!['time_remaining'],
          meetingStart: _upcomingMeetingData!['meeting_start'],
          meetingTerms: _upcomingMeetingData!['meeting_terms'],
          onTimeEnded: () {
            // When timer ends, refresh meeting status
            _checkMeetingStatus();
          },
        ),
      ),
    );
  }

  Widget _buildPreJoinView(
      AppColors customColors, AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Meeting info
        Container(
          padding: const EdgeInsets.only(top: 24, bottom: 16),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.meeting.subject,
                style: TextStyle(
                  color: customColors.primaryText,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${localizations.translate("meeting_id")}: ${widget.meeting.name}',
                style: TextStyle(
                  color: customColors.secondaryText,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),

        // Video preview area
        Expanded(
          flex: 2,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: getCardGradient(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isCameraEnabled ? Icons.videocam : Icons.videocam_off,
                    size: 80,
                    color: _isCameraEnabled
                        ? customColors.success
                        : customColors.danger,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isCameraEnabled
                        ? localizations.translate('camera_ready')
                        : localizations.translate('camera_off'),
                    style: TextStyle(
                      color: customColors.primaryText,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Controls area
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              // Device controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Camera toggle
                  Column(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isCameraEnabled = !_isCameraEnabled;
                          });
                        },
                        icon: Icon(
                          _isCameraEnabled
                              ? Icons.videocam
                              : Icons.videocam_off,
                          color: _isCameraEnabled
                              ? customColors.success
                              : customColors.danger,
                          size: 32,
                        ),
                      ),
                      Text(
                        localizations.translate('camera'),
                        style: TextStyle(
                          color: customColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  // Microphone toggle
                  Column(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isMicrophoneEnabled = !_isMicrophoneEnabled;
                          });
                        },
                        icon: Icon(
                          _isMicrophoneEnabled ? Icons.mic : Icons.mic_off,
                          color: _isMicrophoneEnabled
                              ? customColors.success
                              : customColors.danger,
                          size: 32,
                        ),
                      ),
                      Text(
                        localizations.translate('microphone'),
                        style: TextStyle(
                          color: customColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Join button
              SizedBox(
                width: double.infinity,
                child: DefaultButton(
                  text: _isLoading
                      ? localizations.translate('joining')
                      : localizations.translate('join_meeting'),
                  onTap: _isLoading ? () {} : _showJoinConfirmation,
                  btnColor: customColors.success,
                  btnSHColor: Colors.transparent,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}
