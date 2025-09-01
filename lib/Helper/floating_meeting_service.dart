import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import '../Widgets/floating_meeting_widget.dart';

class FloatingMeetingService {
  static FloatingMeetingService? _instance;
  static FloatingMeetingService get instance =>
      _instance ??= FloatingMeetingService._();

  FloatingMeetingService._();

  OverlayEntry? _overlayEntry;
  Room? _currentRoom;
  bool _isFloatingActive = false;
  Offset _position = const Offset(20, 100);
  OverlayState? _overlayState;
  BuildContext? _context;

  bool get isFloatingActive => _isFloatingActive;
  Room? get currentRoom => _currentRoom;

  void showFloatingMeeting({
    required BuildContext context,
    required Room room,
    VoidCallback? onTap,
    VoidCallback? onClose,
  }) {
    if (_isFloatingActive) {
      hideFloatingMeeting();
    }

    _currentRoom = room;
    _isFloatingActive = true;
    _context = context;

    // الحصول على OverlayState بطريقة آمنة
    _overlayState = Overlay.of(context);

    // التأكد من أن الموضع داخل حدود الشاشة
    final screenSize = MediaQuery.of(context).size;
    _constrainPosition(screenSize);

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => Positioned(
        left: _position.dx,
        top: _position.dy,
        child: Draggable(
          feedback: Material(
            color: Colors.transparent,
            child: FloatingMeetingWidget(
              room: room,
              onTap: onTap,
              onClose: () {
                onClose?.call();
                hideFloatingMeeting();
              },
            ),
          ),
          childWhenDragging: Container(),
          onDragEnd: (details) {
            _position = details.offset;
            if (_context != null && _context!.mounted) {
              final screenSize = MediaQuery.of(_context!).size;
              _constrainPosition(screenSize);
            }
            _updateOverlayPosition();
          },
          child: FloatingMeetingWidget(
            room: room,
            onTap: onTap,
            onClose: () {
              onClose?.call();
              hideFloatingMeeting();
            },
          ),
        ),
      ),
    );

    try {
      _overlayState?.insert(_overlayEntry!);
    } catch (e) {
      debugPrint('Error inserting overlay: $e');
      _isFloatingActive = false;
      _currentRoom = null;
      _overlayEntry = null;
    }
  }

  void hideFloatingMeeting() {
    try {
      if (_overlayEntry != null) {
        _overlayEntry!.remove();
        _overlayEntry = null;
      }
    } catch (e) {
      debugPrint('Error removing overlay: $e');
    }

    _isFloatingActive = false;
    _currentRoom = null;
    _overlayState = null;
    _context = null;
  }

  void _updateOverlayPosition() {
    try {
      if (_overlayEntry != null) {
        _overlayEntry!.markNeedsBuild();
      }
    } catch (e) {
      debugPrint('Error updating overlay position: $e');
    }
  }

  void updatePosition(Offset newPosition) {
    _position = newPosition;
    _updateOverlayPosition();
  }

  // التأكد من أن النافذة داخل حدود الشاشة
  void _constrainPosition(Size screenSize) {
    const widgetWidth = 120.0;
    const widgetHeight = 160.0;

    _position = Offset(
      _position.dx.clamp(0, screenSize.width - widgetWidth),
      _position.dy.clamp(0, screenSize.height - widgetHeight),
    );
  }

  // إعادة بناء الـ overlay عند الحاجة (مثل تغيير اتجاه الشاشة)
  void rebuildOverlay() {
    if (_isFloatingActive && _overlayEntry != null) {
      try {
        _overlayEntry!.markNeedsBuild();
      } catch (e) {
        debugPrint('Error rebuilding overlay: $e');
        // إذا فشل markNeedsBuild، قد نحتاج إلى إعادة إنشاء الـ overlay
        if (_context != null && _context!.mounted && _currentRoom != null) {
          // إعادة إنشاء الـ overlay في الخلفية
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_isFloatingActive && _context != null && _context!.mounted) {
              hideFloatingMeeting();
              showFloatingMeeting(
                context: _context!,
                room: _currentRoom!,
                onTap: () {},
                onClose: () {},
              );
            }
          });
        }
      }
    }
  }

  // معالجة تغيير اتجاه الشاشة
  void handleOrientationChange(Size newScreenSize) {
    if (_isFloatingActive && _context != null && _context!.mounted) {
      _constrainPosition(newScreenSize);
      rebuildOverlay();
    }
  }
}
