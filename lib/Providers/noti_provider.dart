import 'package:flutter/material.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Providers/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService notificationService;
  List<Noti> notifications = [];
  bool isLoading = false;

  NotificationProvider({required this.notificationService});

  Future<void> loadNotifications() async {
    isLoading = true;
    notifyListeners();

    try {
      notifications = await notificationService.getNotifications();
    } catch (e) {
      print('Error loading notifications: $e');
    }
    print('notifications ${notifications.length}');

    isLoading = false;
    notifyListeners();
  }

}
