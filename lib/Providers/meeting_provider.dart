import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../Helper/floating_meeting_service.dart';

class ChatMessage {
  final String sender;
  final String message;
  final DateTime timestamp;
  final bool isMe;

  ChatMessage({
    required this.sender,
    required this.message,
    required this.timestamp,
    required this.isMe,
  });
}

class MeetingProvider extends ChangeNotifier {
  // Room and connection
  late Room _room;
  bool _connecting = true;
  bool _isCallActive = false;

  // Chat
  final List<ChatMessage> _chatMessages = [];
  ScrollController? _chatScrollController;

  // Control states
  bool _isCameraOn = false;
  bool _isMicOn = true;
  bool _isChatVisible = false;
  bool _isScreenSharing = false;

  // Background and floating
  bool _isInBackground = false;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  // Meeting timer
  Timer? _meetingTimer;
  DateTime? _meetingStartTime;
  Duration _meetingDuration = Duration.zero;

  // Provider state

  // Getters
  Room get room => _room;
  bool get connecting => _connecting;
  bool get isCallActive => _isCallActive;
  List<ChatMessage> get chatMessages => _chatMessages;
  bool get isInBackground => _isInBackground;

  // Control states getters
  bool get isCameraOn => _isCameraOn;
  bool get isMicOn => _isMicOn;
  bool get isChatVisible => _isChatVisible;
  bool get isScreenSharing => _isScreenSharing;

  // Meeting timer getters
  Duration get meetingDuration => _meetingDuration;
  String get formattedMeetingDuration {
    final hours = _meetingDuration.inHours;
    final minutes = _meetingDuration.inMinutes.remainder(60);
    final seconds = _meetingDuration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  // Setters
  set chatScrollController(ScrollController? controller) {
    _chatScrollController = controller;
  }

  MeetingProvider() {}

  // Meeting timer methods
  void _startMeetingTimer() {
    _meetingStartTime = DateTime.now();
    _meetingTimer?.cancel();
    _meetingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_meetingStartTime != null) {
        _meetingDuration = DateTime.now().difference(_meetingStartTime!);
        notifyListeners();
      }
    });
  }

  void _stopMeetingTimer() {
    _meetingTimer?.cancel();
    _meetingTimer = null;
    _meetingStartTime = null;
    _meetingDuration = Duration.zero;
  }

  Future<void> _initializeNotifications() async {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _bringAppToForeground();
      },
    );

    await _createNotificationChannel();
  }

  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'lsc_meeting_channel',
      'اجتماعات LSC',
      description: 'إشعارات الاجتماعات النشطة',
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
      enableLights: false,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _initializeBackgroundService() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: 'lsc_meeting_channel',
        initialNotificationTitle: 'اجتماع LSC نشط',
        initialNotificationContent: 'الاجتماع يعمل في الخلفية',
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onStart,
        onBackground: _onIosBackground,
      ),
    );
  }

  void _setupDataReceiver() {
    _room.addListener(_onRoomEvent);

    _room.createListener().listen((event) {
      if (event is DataReceivedEvent) {
        _onDataReceived(event.data, event.participant, event.topic);
      }
    });
  }

  void _onRoomEvent() {
    notifyListeners();
  }

  int _unRadeMessage = 0;

  int get unRadeMessage => _unRadeMessage;

  set unRadeMessage(int value) {
    _unRadeMessage = value;
    notifyListeners();
  }

  void _onDataReceived(
      List<int> data, Participant? participant, String? topic) {
    if (topic == 'lk-chat-topic' && participant != null) {
      try {
        final jsonString = utf8.decode(data);
        final Map<String, dynamic> message = jsonDecode(jsonString);

        if (message.containsKey('message') && message['message'] is String) {
          final chatMessage = ChatMessage(
            sender: participant.identity.isNotEmpty
                ? participant.identity
                : 'مشارك',
            message: message['message'] as String,
            timestamp: DateTime.now(),
            isMe: false,
          );

          _chatMessages.add(chatMessage);
          if (!isChatVisible) {
            unRadeMessage++;
          }
          notifyListeners();

          // التمرير التلقائي للأسفل بعد إضافة الرسالة
          _scrollToBottom();

          debugPrint(
              'Message received from ${participant.identity}: ${message['message']}');
        } else {
          debugPrint('Received invalid message format: $message');
        }
      } catch (error) {
        debugPrint('Error parsing received message: $error');
        debugPrint('Raw data: ${String.fromCharCodes(data)}');
      }
    }
  }

  Future<void> connect(
    String roomUrl,
    String token,
  ) async {
    const options = RoomOptions(
      adaptiveStream: true,
      dynacast: true,
      defaultAudioOutputOptions: AudioOutputOptions(speakerOn: true),
      defaultVideoPublishOptions: VideoPublishOptions(
        simulcast: true,
      ),
    );

    // التحقق من صحة البيانات
    if (roomUrl.isEmpty || token.isEmpty) {
      throw Exception('Room URL and token cannot be empty');
    }

    try {
      _room = Room();
      await _room.connect(roomUrl, token, roomOptions: options).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('Room connection timed out after 30 seconds');
          throw TimeoutException(
              'Connection to room timed out. Please check your internet connection and try again.');
        },
      );

      // إضافة معالجة أخطاء لعمليات الكاميرا
      try {
        await _room.localParticipant?.setCameraEnabled(false);
      } catch (cameraError) {
        debugPrint(
            'Camera setup failed (this is normal on some devices): $cameraError');
      }

      try {
        await _room.localParticipant?.setMicrophoneEnabled(true);
      } catch (micError) {
        debugPrint('Microphone setup failed: $micError');
      }

      try {
        await _room.localParticipant?.setScreenShareEnabled(false);
      } catch (screenError) {
        debugPrint('Screen share setup failed: $screenError');
      }

      _isCallActive = true;
      _startMeetingTimer();
      _startBackgroundService();
      WakelockPlus.enable();
      _initializeNotifications();
      _initializeBackgroundService();
      _setupDataReceiver();
      notifyListeners();
    } catch (error) {
      debugPrint('Could not connect to room: $error');
      _connecting = false;
      notifyListeners();

      // معالجة أخطاء الاتصال المختلفة
      if (error is TimeoutException) {
        throw Exception(
            'Connection timed out. Please check your internet connection and room details.');
      } else if (error.toString().contains('ConnectException')) {
        throw Exception(
            'Failed to connect to the room. Please check your room URL and token.');
      } else if (error.toString().contains('WebSocket')) {
        throw Exception(
            'Network connection failed. Please check your internet connection.');
      } else {
        throw Exception('Failed to join the meeting: ${error.toString()}');
      }
    } finally {
      _connecting = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    final chatMessage = ChatMessage(
      sender: 'أنت',
      message: message.trim(),
      timestamp: DateTime.now(),
      isMe: true,
    );
    _chatMessages.add(chatMessage);

    final messageData = {
      'message': message.trim(),
      'sender': _room.localParticipant?.identity ?? 'أنت',
      'timestamp': DateTime.now().toIso8601String(),
    };

    final jsonString = jsonEncode(messageData);
    try {
      await _room.localParticipant?.publishData(
        utf8.encode(jsonString),
        topic: 'lk-chat-topic',
        reliable: true,
      );
      debugPrint('Message sent successfully: $message');

      // التمرير التلقائي للأسفل بعد إرسال الرسالة
      _scrollToBottom();
    } catch (error) {
      debugPrint('Failed to send message: $error');
    }

    notifyListeners();
  }

  void _startBackgroundService() async {
    final service = FlutterBackgroundService();
    await service.startService();
  }

  void _stopBackgroundService() async {
    final service = FlutterBackgroundService();
    service.invoke('stop');
  }

  void _showPersistentNotification() async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'lsc_meeting_channel',
      'اجتماعات LSC',
      channelDescription: 'إشعارات الاجتماعات النشطة',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      showWhen: true,
      playSound: false,
      enableVibration: false,
      enableLights: false,
      category: AndroidNotificationCategory.service,
      visibility: NotificationVisibility.public,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      888,
      'اجتماع LSC نشط',
      'اضغط للعودة إلى الاجتماع',
      platformChannelSpecifics,
    );
  }

  void _hidePersistentNotification() async {
    await flutterLocalNotificationsPlugin.cancel(888);
  }

  void _bringAppToForeground() {
    if (_isInBackground) {
      _isInBackground = false;
      _hidePersistentNotification();
      notifyListeners();
    }
  }

  void enterBackgroundMode(
      BuildContext context, VoidCallback onReturnToFullScreen) {
    _isInBackground = true;
    _showPersistentNotification();

    if (!context.mounted) return;

    FloatingMeetingService.instance.showFloatingMeeting(
      context: context,
      room: _room,
      onTap: onReturnToFullScreen,
      onClose: () async {
        await disconnect();
      },
    );

    notifyListeners();
  }

  void exitBackgroundMode() {
    FloatingMeetingService.instance.hideFloatingMeeting();
    _hidePersistentNotification();
    _isInBackground = false;
    notifyListeners();
  }

  Future<void> disconnect() async {
    // التحقق من أن Provider لم يتم تدميره

    _isCallActive = false;
    _stopMeetingTimer();

    // تنظيف الموارد الأساسية أولاً
    _stopBackgroundService();
    _hidePersistentNotification();
    FloatingMeetingService.instance.hideFloatingMeeting();

    _room.disconnect();
    WakelockPlus.disable();
    notifyListeners();
  }

  // التمرير التلقائي للأسفل
  void _scrollToBottom() {
    if (_chatScrollController != null && _chatScrollController!.hasClients) {
      // استخدام Future.delayed لضمان تحديث الـ UI أولاً
      // استخدام تأخير أطول قليلاً لضمان تحديث القائمة تماماً
      Future.delayed(const Duration(milliseconds: 150), () {
        if (_chatScrollController != null &&
            _chatScrollController!.hasClients) {
          // التأكد من الوصول للأسفل تماماً بإضافة padding إضافي قليل
          final maxScrollExtent =
              _chatScrollController!.position.maxScrollExtent;

          // أولاً jumpTo للانتقال السريع إذا كان البعد كبيراً، ثم animateTo للحركة السلسة
          if (_chatScrollController!.position.pixels < maxScrollExtent - 100) {
            _chatScrollController!.jumpTo(maxScrollExtent + 10);
          } else {
            _chatScrollController!.animateTo(
              maxScrollExtent + 10,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
            );
          }
        }
      });
    }
  }

  // التحقق من حالة مشاركة الشاشة
  bool _checkScreenShareStatus() {
    final participant = _room.localParticipant;
    if (participant == null) return false;

    for (final pub in participant.trackPublications.values) {
      if (pub.kind == TrackType.VIDEO &&
          pub.source == TrackSource.screenShareVideo &&
          pub.track != null) {
        return true;
      }
    }
    return false;
  }

  // تحديث حالة مشاركة الشاشة
  void _updateScreenShareStatus() {
    _isScreenSharing = _checkScreenShareStatus();
    notifyListeners();
  }

  // تحديث حالات المشارك
  void _updateParticipantStates() {
    _isCameraOn = _room.localParticipant?.isCameraEnabled() ?? false;
    _isMicOn = _room.localParticipant?.isMicrophoneEnabled() ?? false;
    _isScreenSharing = _checkScreenShareStatus();
    notifyListeners();
  }

  // التحكم في الكاميرا
  Future<void> toggleCamera() async {
    try {
      final newState = !_isCameraOn;
      await _room.localParticipant?.setCameraEnabled(newState);
      _isCameraOn = newState;
      notifyListeners();
      debugPrint('Camera toggled to: $newState');
    } catch (error) {
      debugPrint('Camera toggle failed: $error');
      rethrow; // إعادة الخطأ ليتم التعامل معه في الـ UI
    }
  }

  // التحكم في الميكروفون
  Future<void> toggleMic() async {
    try {
      final newState = !_isMicOn;
      await _room.localParticipant?.setMicrophoneEnabled(newState);
      _isMicOn = newState;
      notifyListeners();
      debugPrint('Microphone toggled to: $newState');
    } catch (error) {
      debugPrint('Microphone toggle failed: $error');
      rethrow; // إعادة الخطأ ليتم التعامل معه في الـ UI
    }
  }

  // التحكم في مشاركة الشاشة
  Future<void> toggleScreenShare() async {
    try {
      final newState = !_isScreenSharing;
      await _room.localParticipant?.setScreenShareEnabled(newState);

      // انتظار قليل لتحديث حالة الـ track
      await Future.delayed(const Duration(milliseconds: 100));
      _updateScreenShareStatus();

      debugPrint('Screen share toggled to: $newState');
    } catch (error) {
      debugPrint('Screen share toggle failed: $error');
      rethrow; // إعادة الخطأ ليتم التعامل معه في الـ UI
    }
  }

  // التحكم في رؤية الدردشة
  void toggleChat() {
    _isChatVisible = !_isChatVisible;
    unRadeMessage = 0;
    notifyListeners();
    debugPrint('Chat visibility toggled to: $_isChatVisible');
  }

  // إعداد المستمعين للأحداث
  void setupControlListeners() {
    _room.localParticipant?.addListener(_updateParticipantStates);
    _room.addListener(_updateScreenShareStatus);
  }

  // إزالة المستمعين
  void removeControlListeners() {
    _room.localParticipant?.removeListener(_updateParticipantStates);
    _room.removeListener(_updateScreenShareStatus);
  }

  @override
  void dispose() {
    super.dispose();
  }

  close() {
    _room.removeListener(_onRoomEvent);
    _stopMeetingTimer();

    // تنظيف الـ room بشكل آمن
    try {
      _room.dispose();
    } catch (e) {
      debugPrint('Error disposing room: $e');
    }

    // تنظيف الخدمات الخلفية
    try {
      _stopBackgroundService();
      _hidePersistentNotification();
      FloatingMeetingService.instance.hideFloatingMeeting();
    } catch (e) {
      debugPrint('Error cleaning up services: $e');
    }
  }

  @pragma('vm:entry-point')
  static void _onStart(ServiceInstance service) async {
    if (service is AndroidServiceInstance) {
      service.on('setAsForeground').listen((event) {
        service.setAsForegroundService();
      });

      service.on('setAsBackground').listen((event) {
        service.setAsBackgroundService();
      });
    }

    service.on('stop').listen((event) {
      service.stopSelf();
    });

    // تحديث الإشعار كل 30 ثانية
    Timer.periodic(const Duration(seconds: 30), (timer) async {
      if (service is AndroidServiceInstance) {
        if (await service.isForegroundService()) {
          final now = DateTime.now();
          final timeString =
              "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
          service.setForegroundNotificationInfo(
            title: "اجتماع LSC نشط",
            content: "الاجتماع يعمل في الخلفية - $timeString",
          );
        }
      }
    });
  }

  // Helper functions لتجنب التكرار في معالجة المشاركين والفيديو

  /// العثور على أول مشارك لديه فيديو نشط
  Map<String, dynamic> findActiveVideoParticipant() {
    VideoTrack? activeVideoTrack;
    String participantName = 'الاجتماع';

    // البحث في المشاركين النشطين
    final participants = <Participant>[];
    if (_room.localParticipant != null) {
      participants.add(_room.localParticipant!);
    }
    participants.addAll(_room.remoteParticipants.values);

    for (final participant in participants) {
      for (final pub in participant.trackPublications.values) {
        if (pub.kind == TrackType.VIDEO &&
            pub.track is VideoTrack &&
            pub.subscribed &&
            !pub.muted) {
          activeVideoTrack = pub.track as VideoTrack;
          participantName = participant.identity.isNotEmpty
              ? participant.identity
              : (participant == _room.localParticipant ? 'أنت' : 'مشارك');
          break;
        }
      }
      if (activeVideoTrack != null) break;
    }

    return {
      'videoTrack': activeVideoTrack,
      'participantName': participantName,
      'participants': participants,
    };
  }

  /// الحصول على جميع المشاركين مع فرز لأولوية مشاركة الشاشة
  List<Participant> getSortedParticipants() {
    final participants = <Participant>{};
    if (_room.localParticipant != null) {
      participants.add(_room.localParticipant!);
    }
    participants.addAll(_room.remoteParticipants.values);

    final sortedParticipants = participants.toList();
    sortedParticipants.sort((a, b) {
      bool aHasScreenShare = false;
      bool bHasScreenShare = false;

      for (final pub in a.trackPublications.values) {
        if (pub.kind == TrackType.VIDEO &&
            pub.source == TrackSource.screenShareVideo &&
            pub.track != null) {
          aHasScreenShare = true;
          break;
        }
      }

      for (final pub in b.trackPublications.values) {
        if (pub.kind == TrackType.VIDEO &&
            pub.source == TrackSource.screenShareVideo &&
            pub.track != null) {
          bHasScreenShare = true;
          break;
        }
      }

      if (aHasScreenShare && !bHasScreenShare) return -1;
      if (!aHasScreenShare && bHasScreenShare) return 1;
      return 0;
    });

    return sortedParticipants;
  }

  @pragma('vm:entry-point')
  static Future<bool> _onIosBackground(ServiceInstance service) async {
    return true;
  }
}
