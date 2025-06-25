import 'package:flutter/cupertino.dart';
import 'package:lsc/Helper/noti_repository.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';

import 'noti_provider.dart';

class NotificationService {
  final NotiRepository _notiRepository;

  NotificationService({
    required NotiRepository notiRepository,
  }) : _notiRepository = notiRepository;

  Future<void> initializeNotifications( ) async {
    try {

      final response = await OtherApis.getNotifications();
      await _notiRepository.insertOrUpdateNotis(response);
    } catch (e) {
      print('Error initializing notifications: $e');
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final unread = await _notiRepository.getUnreadCount();
      return unread;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _notiRepository.markAllAsRead();
    } catch (e) {
      print('Error marking all as read: $e');
    }
  }

  Future<void> refreshNotifications() async {
    try {
      final currentNotis = await _notiRepository.getAllNotis();
      // print("currentNotis ${currentNotis.length}");

      final currentNotiNames = currentNotis.map((noti) => noti.name).toSet();
      // print("currentNotiNames ${currentNotiNames}");

      final response = await OtherApis.getNotifications();
      // print("freshNotis ${response}");

      final newNotis = response
          .where((noti) => !currentNotiNames.contains(noti.name))
          .toList();
      // print("newNotis ${newNotis}");

      if (newNotis.isNotEmpty) {
        await _notiRepository.insertOrUpdateNotis(newNotis);
      }
    } catch (e) {
      print('Error refreshing notifications: $e');
    }
  }

  Future<List<Noti>> getNotifications() async {
    return await _notiRepository.getAllNotis();
  }

  Future<List<Noti>> getUnreadNotifications() async {
    return await _notiRepository.getUnreadNotis();
  }

  Future<void> markNotificationAsRead(String name) async {
    await _notiRepository.markAsRead(name);
  }
}
