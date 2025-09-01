import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:livekit_client/livekit_client.dart' as livekit;
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Pages/Meetings/meeting_page.dart';
import 'package:provider/provider.dart';
import '../../Providers/meeting_provider.dart';
import '../../Helper/floating_meeting_service.dart';

class LiveKitCallPage extends StatefulWidget {
  final String? roomUrl; // e.g. wss://your-server
  final String? token; // access token for the room
  const LiveKitCallPage({super.key, this.roomUrl, this.token});

  @override
  State<LiveKitCallPage> createState() => _LiveKitCallPageState();
}

class _LiveKitCallPageState extends State<LiveKitCallPage>
    with WidgetsBindingObserver {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  late MeetingProvider _meetingProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _meetingProvider = Provider.of<MeetingProvider>(context, listen: false);
    _meetingProvider.chatScrollController = _chatScrollController;
    _connect();

    // إعداد المستمعين للأحداث بعد الاتصال
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _meetingProvider.setupControlListeners();
    });
  }

  Future<void> _connect() async {
    try {
      if (widget.roomUrl != null) {
        await _meetingProvider.connect(
          widget.roomUrl!,
          widget.token!,
        );
      }
    } catch (error) {
      debugPrint('Could not connect to room: $error');

      if (mounted) {
        // عرض رسالة خطأ واضحة للمستخدم
        String errorMessage = 'فشل في الانضمام للاجتماع';

        if (error.toString().contains('timeout') ||
            error.toString().contains('Timeout')) {
          errorMessage =
              'انتهت مهلة الاتصال. يرجى التحقق من اتصال الإنترنت وحاول مرة أخرى.';
        } else if (error.toString().contains('ConnectException')) {
          errorMessage =
              'فشل في الاتصال بالغرفة. يرجى التحقق من رابط الغرفة والبيانات.';
        } else if (error.toString().contains('disposed')) {
          errorMessage = 'حدث خطأ في النظام. يرجى إعادة تشغيل التطبيق.';
        } else if (error.toString().contains('WebSocket')) {
          errorMessage =
              'مشكلة في اتصال الشبكة. يرجى التحقق من اتصال الإنترنت.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'إعادة المحاولة',
              textColor: Colors.white,
              onPressed: () {
                _connect();
              },
            ),
          ),
        );

        // العودة إلى الشاشة السابقة بعد تأخير
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    }
  }

  void _sendMessage(String message) {
    if (message.trim().isEmpty) return;

    _chatController.clear();
    _meetingProvider.sendMessage(message.trim());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (_meetingProvider.isCallActive) {
          _meetingProvider.enterBackgroundMode(context, () {
            _meetingProvider.exitBackgroundMode();
            if (mounted) {
              setState(() {});
            }
          });
        }
        break;
      case AppLifecycleState.resumed:
        if (_meetingProvider.isInBackground) {
          _meetingProvider.exitBackgroundMode();
        }
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _meetingProvider.removeControlListeners();

    if (!_meetingProvider.isInBackground) {
      _meetingProvider.close();
    }
    _chatController.dispose();
    _chatScrollController.dispose();

    super.dispose();
  }

  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('الخروج من الاجتماع'),
              content:
                  const Text('هل تريد الاستمرار في تشغيل الاجتماع في الخلفية؟'),
              actions: [
                TextButton(
                  onPressed: () {
                    // تشغيل في الخلفية مع النافذة العائمة
                    _meetingProvider.enterBackgroundMode(context, () {
                      _meetingProvider.exitBackgroundMode();

                      if (mounted) {
                        setState(() {});
                      } else {
                        To(MeetingPage());
                      }
                    });
                    Navigator.of(context).pop(true);
                  },
                  child: const Text('نعم، تشغيل في الخلفية'),
                ),
                TextButton(
                  onPressed: () async {
                    await _meetingProvider.disconnect();
                    if (mounted) {
                      Navigator.of(context).pop(true); // الخروج نهائياً
                    }
                  },
                  child: const Text('لا، إنهاء الاجتماع'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        if (FloatingMeetingService.instance.isFloatingActive) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            FloatingMeetingService.instance
                .handleOrientationChange(MediaQuery.of(context).size);
          });
        }

        return WillPopScope(
            onWillPop: () async {
              // عرض حوار للسؤال عما إذا كان المستخدم يريد مغادرة الاجتماع أم تشغيله في الخلفية
              return await _showExitDialog(context);
            },
            child: Scaffold(
              backgroundColor: Colors.black,
              body: SafeArea(
                child: Stack(
                  children: [
                    _meetingProvider.connecting
                        ? const Center(child: CircularProgressIndicator())
                        : _ParticipantsView(room: _meetingProvider.room),
                    Positioned(
                      top: 16,
                      left: 16,
                      child: IconButton(
                          color: Colors.white,
                          icon: const Icon(Icons.close),
                          onPressed: () async {
                            if (await _showExitDialog(context)) {
                              Navigator.pop(context);
                            }
                          }),
                    ),
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Consumer<MeetingProvider>(
                        builder: (context, provider, child) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  provider.formattedMeetingDuration,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily:
                                        'monospace', // للحصول على عرض ثابت للأرقام
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Consumer<MeetingProvider>(
                          builder: (context, meetingProvider, child) {
                            return _ControlsView(
                              room: meetingProvider.room,
                              chatMessages: meetingProvider.chatMessages,
                              onSendMessage: _sendMessage,
                              chatController: _chatController,
                              chatScrollController: _chatScrollController,
                              meetingProvider: meetingProvider,
                              onHangUp: () async {
                                if (await _showExitDialog(context)) {
                                  Navigator.pop(context);
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ));
      },
    );
  }
}

class _ParticipantsView extends StatefulWidget {
  final livekit.Room room;

  const _ParticipantsView({required this.room});

  @override
  State<_ParticipantsView> createState() => _ParticipantsViewState();
}

class _ParticipantsViewState extends State<_ParticipantsView> {
  late MeetingProvider _meetingProvider;

  @override
  void initState() {
    super.initState();
    _meetingProvider = Provider.of<MeetingProvider>(context, listen: false);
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
    // استخدام helper function من MeetingProvider للحصول على المشاركين المرتبين
    final sortedParticipants = _meetingProvider.getSortedParticipants();

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          childAspectRatio: 1,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2),
      itemCount: sortedParticipants.length,
      itemBuilder: (context, index) {
        final participant = sortedParticipants[index];

        // Find the first available subscribed video track for this participant.
        livekit.VideoTrack? videoTrack;
        bool isCameraEnabled = false;
        bool isScreenShare = false;

        // Check for screen share first, then camera
        for (final pub in participant.trackPublications.values) {
          if (pub.kind == livekit.TrackType.VIDEO &&
              pub.track is livekit.VideoTrack) {
            if (pub.source == livekit.TrackSource.screenShareVideo) {
              videoTrack = pub.track as livekit.VideoTrack;
              isCameraEnabled = pub.subscribed && !pub.muted;
              isScreenShare = true;
              break;
            }
          }
        }

        // If no screen share, look for camera
        if (videoTrack == null) {
          for (final pub in participant.trackPublications.values) {
            if (pub.kind == livekit.TrackType.VIDEO &&
                pub.track is livekit.VideoTrack &&
                pub.source == livekit.TrackSource.camera) {
              videoTrack = pub.track as livekit.VideoTrack;
              isCameraEnabled = pub.subscribed && !pub.muted;
              isScreenShare = false;
              break;
            }
          }
        }

        return videoTrack == null || !isCameraEnabled
            ? Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.grey[800]!,
                      Colors.grey[900]!,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[700],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      participant.identity.isNotEmpty
                          ? participant.identity
                          : 'المشارك',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : Stack(
                children: [
                  livekit.VideoTrackRenderer(
                    videoTrack,
                    fit: livekit.VideoViewFit.cover,
                  ),
                  if (isScreenShare)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.screen_share,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'مشاركة الشاشة',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
      },
    );
  }
}

class _ControlsView extends StatelessWidget {
  final livekit.Room room;
  final List<ChatMessage> chatMessages;
  final Function(String) onSendMessage;
  final TextEditingController chatController;
  final ScrollController chatScrollController;
  final MeetingProvider meetingProvider;
  final Function() onHangUp;

  const _ControlsView({
    required this.room,
    required this.chatMessages,
    required this.onSendMessage,
    required this.chatController,
    required this.chatScrollController,
    required this.meetingProvider,
    required this.onHangUp,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingProvider>(
      builder: (context, provider, child) {
        return Stack(
          alignment: Alignment.bottomCenter,
          fit: StackFit.expand,
          children: [
            if (provider.isChatVisible)
              Positioned(
                bottom: 80,
                right: 20,
                child: Container(
                  width: 300,
                  height: 400,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            topRight: Radius.circular(15),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.chat, color: Colors.white),
                            const SizedBox(width: 10),
                            const Text(
                              'الشات',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon:
                                  const Icon(Icons.close, color: Colors.white),
                              onPressed: () => provider.toggleChat(),
                              iconSize: 20,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          controller: chatScrollController,
                          padding: const EdgeInsets.all(10),
                          itemCount: chatMessages.length,
                          itemBuilder: (context, index) {
                            final message = chatMessages[index];
                            return _buildChatBubble(message);
                          },
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(15),
                            bottomRight: Radius.circular(15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: chatController,
                                decoration: const InputDecoration(
                                  hintText: 'اكتب رسالة...',
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                ),
                                onSubmitted: onSendMessage,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.send, color: Colors.blue),
                              onPressed: () =>
                                  onSendMessage(chatController.text),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Card(
                color: Colors.grey.withOpacity(0.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 10.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: !provider.isMicOn ? Colors.red : null),
                        child: IconButton(
                          icon: Icon(
                              provider.isMicOn ? Icons.mic : Icons.mic_off),
                          onPressed: () async {
                            try {
                              await provider.toggleMic();
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('فشل في تشغيل/إيقاف الميكروفون'),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                          color: Colors.white,
                          tooltip: 'Toggle Microphone',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: !provider.isCameraOn ? Colors.red : null),
                        child: IconButton(
                          icon: Icon(provider.isCameraOn
                              ? Icons.videocam
                              : Icons.videocam_off),
                          onPressed: () async {
                            try {
                              await provider.toggleCamera();
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('فشل في تشغيل/إيقاف الكاميرا'),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                          color: Colors.white,
                          tooltip: 'Toggle Camera',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: provider.isScreenSharing ? Colors.green : null,
                        ),
                        child: IconButton(
                          icon: Icon(provider.isScreenSharing
                              ? Icons.stop_screen_share
                              : Icons.screen_share),
                          onPressed: () async {
                            try {
                              await provider.toggleScreenShare();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(provider.isScreenSharing
                                        ? 'تم بدء مشاركة الشاشة'
                                        : 'تم إيقاف مشاركة الشاشة'),
                                    backgroundColor: provider.isScreenSharing
                                        ? Colors.green
                                        : Colors.orange,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('خطأ في مشاركة الشاشة: $error'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          color: Colors.white,
                          tooltip: 'Toggle Screen Share',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: provider.isChatVisible ? Colors.blue : null,
                        ),
                        child: Badge(
                          label: Text(
                            provider.unRadeMessage.toString(),
                            style: TextStyle(fontSize: 8, color: Colors.white),
                          ),
                          isLabelVisible: provider.unRadeMessage > 0,
                          child: IconButton(
                            icon: const Icon(Icons.chat),
                            onPressed: () => provider.toggleChat(),
                            color: Colors.white,
                            tooltip: 'Toggle Chat',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.call_end),
                        onPressed: onHangUp,
                        color: Colors.red,
                        tooltip: 'Hang Up',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChatBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment:
            message.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isMe) ...[
            CircleAvatar(
              radius: 15,
              backgroundColor: Colors.grey[300],
              child: const Icon(Icons.person, size: 18, color: Colors.grey),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: message.isMe ? Colors.blue : Colors.grey[200],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!message.isMe)
                    Text(
                      message.sender,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: message.isMe ? Colors.white70 : Colors.grey[600],
                      ),
                    ),
                  Text(
                    message.message,
                    style: TextStyle(
                      color: message.isMe ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 10,
                      color: message.isMe ? Colors.white70 : Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (message.isMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 15,
              backgroundColor: Colors.blue[100],
              child: const Icon(Icons.person, size: 18, color: Colors.blue),
            ),
          ],
        ],
      ),
    );
  }
}
