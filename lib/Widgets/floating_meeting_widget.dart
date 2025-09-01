import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

class FloatingMeetingWidget extends StatefulWidget {
  final Room room;
  final VoidCallback? onTap;
  final VoidCallback? onClose;

  const FloatingMeetingWidget({
    Key? key,
    required this.room,
    this.onTap,
    this.onClose,
  }) : super(key: key);

  @override
  State<FloatingMeetingWidget> createState() => _FloatingMeetingWidgetState();
}

class _FloatingMeetingWidgetState extends State<FloatingMeetingWidget> {
  bool _isMicOn = true;
  bool _isCameraOn = false;

  @override
  void initState() {
    super.initState();
    widget.room.addListener(_onRoomUpdate);
    _updateStates();
  }

  @override
  void dispose() {
    widget.room.removeListener(_onRoomUpdate);
    super.dispose();
  }

  void _onRoomUpdate() {
    if (mounted) {
      _updateStates();
    }
  }

  void _updateStates() {
    setState(() {
      _isMicOn = widget.room.localParticipant?.isMicrophoneEnabled() ?? false;
      _isCameraOn = widget.room.localParticipant?.isCameraEnabled() ?? false;
    });
  }

  void _toggleMic() async {
    try {
      final newState = !_isMicOn;
      await widget.room.localParticipant?.setMicrophoneEnabled(newState);
      if (mounted) {
        setState(() {
          _isMicOn = newState;
        });
      }
    } catch (error) {
      debugPrint('Floating mic toggle failed: $error');
    }
  }

  void _toggleCamera() async {
    try {
      final newState = !_isCameraOn;
      await widget.room.localParticipant?.setCameraEnabled(newState);
      if (mounted) {
        setState(() {
          _isCameraOn = newState;
        });
      }
    } catch (error) {
      debugPrint('Floating camera toggle failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        // استخدام الـ helper function من MeetingProvider للعثور على الفيديو النشط
        // لكن بما أن هذا widget منفصل، سنبقي المنطق هنا لتجنب التعقيد
        VideoTrack? activeVideoTrack;
        String participantName = 'الاجتماع';

        // البحث في المشاركين النشطين
        final participants = <Participant>[
          if (widget.room.localParticipant != null)
            widget.room.localParticipant!,
          ...widget.room.remoteParticipants.values,
        ];

        for (final participant in participants) {
          for (final pub in participant.trackPublications.values) {
            if (pub.kind == TrackType.VIDEO &&
                pub.track is VideoTrack &&
                pub.subscribed &&
                !pub.muted) {
              activeVideoTrack = pub.track as VideoTrack;
              participantName = participant.identity.isNotEmpty
                  ? participant.identity
                  : (participant == widget.room.localParticipant
                      ? 'أنت'
                      : 'مشارك');
              break;
            }
          }
          if (activeVideoTrack != null) break;
        }

        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 120,
            height: 160,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  // الفيديو أو الخلفية
                  if (activeVideoTrack != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: VideoTrackRenderer(
                          activeVideoTrack,
                          fit: VideoViewFit.cover,
                        ),
                      ),
                    )
                  else
                    Container(
                      color: Colors.grey[800],
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people,
                              color: Colors.white,
                              size: 30,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              participantName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),

                  // أزرار التحكم
                  Positioned(
                    bottom: 4,
                    left: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          GestureDetector(
                            onTap: _toggleMic,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: _isMicOn ? Colors.green : Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _isMicOn ? Icons.mic : Icons.mic_off,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _toggleCamera,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: _isCameraOn ? Colors.green : Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _isCameraOn
                                    ? Icons.videocam
                                    : Icons.videocam_off,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                          if (widget.onClose != null)
                            GestureDetector(
                              onTap: widget.onClose,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.call_end,
                                  color: Colors.white,
                                  size: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // عداد المشاركين
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.people,
                            color: Colors.white,
                            size: 10,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${participants.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
