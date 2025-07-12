import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

class LiveKitCallPage extends StatefulWidget {
  final String roomUrl; // e.g. wss://your-server
  final String token; // access token for the room
  const LiveKitCallPage(
      {super.key, required this.roomUrl, required this.token});

  @override
  State<LiveKitCallPage> createState() => _LiveKitCallPageState();
}

class _LiveKitCallPageState extends State<LiveKitCallPage> {
  final Room _room = Room();
  bool _connecting = true;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    // adaptiveStream and dynacast help bandwidth usage
    const options = RoomOptions(
      adaptiveStream: true,
      dynacast: true,
      defaultVideoPublishOptions: VideoPublishOptions(
        simulcast: true,
      ),
    );
    try {
      await _room.connect(widget.roomUrl, widget.token, roomOptions: options);
      await _room.localParticipant?.setCameraEnabled(true);
      await _room.localParticipant?.setMicrophoneEnabled(true);
    } catch (error) {
      debugPrint('Could not connect to room: $error');
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  @override
  void dispose() {
    _room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            _connecting
                ? const Center(child: CircularProgressIndicator())
                : _ParticipantsView(room: _room),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _ControlsView(room: _room),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                color: Colors.white,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantsView extends StatefulWidget {
  final Room room;
  const _ParticipantsView({required this.room});

  @override
  State<_ParticipantsView> createState() => _ParticipantsViewState();
}

class _ParticipantsViewState extends State<_ParticipantsView> {
  @override
  void initState() {
    super.initState();
    widget.room.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.room.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Gather all participants (local + remote) into a single iterable
    final participants = <Participant>{
      if (widget.room.localParticipant != null) widget.room.localParticipant!,
      ...widget.room.remoteParticipants.values,
    };
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 9 / 16,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2),
      itemCount: participants.length,
      itemBuilder: (context, index) {
        final participant = participants.elementAt(index);

        // Find the first available subscribed video track for this participant.
        VideoTrack? videoTrack;
        for (final pub in participant.trackPublications.values) {
          if (pub.kind == TrackType.VIDEO && pub.track is VideoTrack) {
            videoTrack = pub.track as VideoTrack;
            break;
          }
        }

        return videoTrack == null
            ? Container(color: Colors.grey)
            : VideoTrackRenderer(videoTrack);
      },
    );
  }
}

class _ControlsView extends StatefulWidget {
  final Room room;
  const _ControlsView({required this.room});

  @override
  State<_ControlsView> createState() => _ControlsViewState();
}

class _ControlsViewState extends State<_ControlsView> {
  bool _isCameraOn = true;
  bool _isMicOn = true;

  @override
  void initState() {
    super.initState();
    // Initialize state from the local participant
    _isCameraOn = widget.room.localParticipant?.isCameraEnabled() ?? false;
    _isMicOn = widget.room.localParticipant?.isMicrophoneEnabled() ?? false;

    // Listen for changes
    widget.room.localParticipant?.addListener(_onParticipantChanged);
  }

  @override
  void dispose() {
    widget.room.localParticipant?.removeListener(_onParticipantChanged);
    super.dispose();
  }

  void _onParticipantChanged() {
    //
    if (!mounted) return;
    setState(() {
      _isCameraOn = widget.room.localParticipant?.isCameraEnabled() ?? false;
      _isMicOn = widget.room.localParticipant?.isMicrophoneEnabled() ?? false;
    });
  }

  void _toggleCamera() async {
    await widget.room.localParticipant?.setCameraEnabled(!_isCameraOn);
  }

  void _toggleMic() async {
    await widget.room.localParticipant?.setMicrophoneEnabled(!_isMicOn);
  }

  void _hangUp() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(_isMicOn ? Icons.mic : Icons.mic_off),
              onPressed: _toggleMic,
              color: Colors.white,
              tooltip: 'Toggle Microphone',
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: Icon(_isCameraOn ? Icons.videocam : Icons.videocam_off),
              onPressed: _toggleCamera,
              color: Colors.white,
              tooltip: 'Toggle Camera',
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.call_end),
              onPressed: _hangUp,
              color: Colors.red,
              tooltip: 'Hang Up',
            ),
          ],
        ),
      ),
    );
  }
}
