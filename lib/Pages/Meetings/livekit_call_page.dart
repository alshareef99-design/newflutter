// import 'package:flutter/material.dart';
// import 'package:livekit_client/livekit_client.dart';

// class LiveKitCallPage extends StatefulWidget {
//   final String roomUrl; // e.g. wss://your-server
//   final String token; // access token for the room
//   const LiveKitCallPage(
//       {super.key, required this.roomUrl, required this.token});

//   @override
//   State<LiveKitCallPage> createState() => _LiveKitCallPageState();
// }

// class _LiveKitCallPageState extends State<LiveKitCallPage> {
//   final Room _room = Room();
//   bool _connecting = true;

//   @override
//   void initState() {
//     super.initState();
//     _connect();
//   }

//   Future<void> _connect() async {
//     // adaptiveStream and dynacast help bandwidth usage
//     const options = RoomOptions(adaptiveStream: true, dynacast: true);
//     try {
//       await _room.connect(widget.roomUrl, widget.token, roomOptions: options);
//       await _room.localParticipant?.setCameraEnabled(true);
//       await _room.localParticipant?.setMicrophoneEnabled(true);
//     } catch (error) {
//       debugPrint('Could not connect to room: $error');
//       if (mounted) Navigator.of(context).pop();
//     } finally {
//       if (mounted) setState(() => _connecting = false);
//     }
//   }

//   @override
//   void dispose() {
//     _room.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SafeArea(
//         child: Stack(
//           children: [
//             _connecting
//                 ? const Center(child: CircularProgressIndicator())
//                 : _ParticipantsView(room: _room),
//             Positioned(
//               top: 16,
//               left: 16,
//               child: IconButton(
//                 color: Colors.white,
//                 icon: const Icon(Icons.close),
//                 onPressed: () => Navigator.of(context).pop(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ParticipantsView extends StatefulWidget {
//   final Room room;
//   const _ParticipantsView({required this.room});

//   @override
//   State<_ParticipantsView> createState() => _ParticipantsViewState();
// }

// class _ParticipantsViewState extends State<_ParticipantsView> {
//   @override
//   void initState() {
//     super.initState();
//     widget.room.addListener(_onChange);
//   }

//   @override
//   void dispose() {
//     widget.room.removeListener(_onChange);
//     super.dispose();
//   }

//   void _onChange() {
//     setState(() {});
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Gather all participants (local + remote) into a single iterable
//     final participants = <Participant>{
//       if (widget.room.localParticipant != null) widget.room.localParticipant!,
//       ...widget.room.remoteParticipants.values,
//     };
//     return GridView.builder(
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 2,
//           childAspectRatio: 9 / 16,
//           mainAxisSpacing: 2,
//           crossAxisSpacing: 2),
//       itemCount: participants.length,
//       itemBuilder: (context, index) {
//         final participant = participants.elementAt(index);

//         // Find the first available subscribed video track for this participant.
//         VideoTrack? videoTrack;
//         for (final pub in participant.trackPublications.values) {
//           if (pub.kind == TrackType.VIDEO && pub.track is VideoTrack) {
//             videoTrack = pub.track as VideoTrack;
//             break;
//           }
//         }

//         return videoTrack == null
//             ? Container(color: Colors.grey)
//             : VideoTrackRenderer(videoTrack);
//       },
//     );
//   }
// }
