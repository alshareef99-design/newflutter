import 'package:flutter/material.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Providers/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService notificationService;
  List<Noti> notifications = [];
  bool isLoading = false;
  int _unreadCount = 0;

  NotificationProvider({required this.notificationService});

  int get unreadCount => _unreadCount;

  Future<void> loadNotifications() async {
    isLoading = true;
    notifyListeners();

    try {
      notifications = await notificationService.getNotifications();
      _unreadCount = await notificationService.getUnreadCount();
    } catch (e) {
      print('Error loading notifications: $e');
    }
    print('notifications ${notifications.length}');

    isLoading = false;
    notifyListeners();
  }

  void decrementUnreadCount() {
    if (_unreadCount > 0) {
      _unreadCount--;
      notifyListeners();
    }
  }

  // Reset notifications when user logs out
  void resetNotifications() {
    notifications = [];
    _unreadCount = 0;
    notifyListeners();
  }
}
