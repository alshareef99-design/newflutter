import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/cupertino.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:lsc/Helper/database_helper.dart';
import 'package:lsc/Helper/noti_repository.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/main.dart';
import 'package:provider/provider.dart';

import '../Models/users.dart';
import '../Models/menu_items.dart';

class PermissionsProvider extends ChangeNotifier {
  final List<String> _pages = [];
  final List<MenuItems> _pagesItems = [];
  List<String> get pages => _pages;
  List<MenuItems> get pagesItems => _pagesItems;

  final List<String> _services = [];
  final List<MenuItems> _servicesItems = [];
  List<String> get services => _services;
  List<MenuItems> get servicesItems => _servicesItems;

  PermissionsProvider() {
    if (prefs.containsKey('isRemember') &&
        prefs.getString('isRemember') == 'true') {
      _currentUser =
          Users.fromJson(jsonDecode(prefs.getString('user') ?? '{}'));

      print('getStringplan ${prefs.getString('plan')}');
      if (prefs.getString('plan') != null&&prefs.getString('plan')!='null') {
        _currentUserPlan = SubscriptionPlan.fromJson(
            jsonDecode(prefs.getString('plan') ?? '{}'));
      } else {
        _currentUserPlan = null;
      }
      if (prefs.getString('token') != null) {
        _token = prefs.getString('token');
      } else {
        _token = null;
      }
      _isSubscribed = _currentUserPlan != null;
    }
  }

  Users? _currentUser;
  Users? get currentUser => _currentUser;

  bool? _isSubscribed;
  bool get isSubscribed => _isSubscribed ?? false;

  SubscriptionPlan? _currentUserPlan;
  SubscriptionPlan? get currentUserPlan => _currentUserPlan;

  String? _token;
  String? get getToken => _token;

  void reLogin(Users user) {
    _currentUser = user;
    notifyListeners();
  }

  void loginUser(Users user, SubscriptionPlan? plan, String token,
      Map<dynamic, dynamic> others, bool isRemember) async {
    _token = token;
    _currentUser = user;
    if (plan != null) {
      _currentUserPlan = plan;
      _isSubscribed = true;
    } else {
      _isSubscribed = false;
    }
    
    // Always save token and user data for current session (needed for FCM registration)
    await prefs.setString('token', token);
    await prefs.setString('user', jsonEncode(user.toJson()));
    if(plan != null){
      await prefs.setString('plan', jsonEncode(plan.toJson()));
    }
    
    // Only set isRemember flag if user wants to stay logged in
    if (isRemember) {
      await prefs.setString('isRemember', isRemember.toString());
    } else {
      // Clear the remember flag if user doesn't want to be remembered
      await prefs.remove('isRemember');
    }

    notifyListeners();
  }

  void logout() async {
    _currentUser = null;

    // Clear notifications when logging out (skip on web)
    if (!kIsWeb) {
      final databaseHelper = DatabaseHelper.instance;
      final notiRepository = NotiRepository(databaseHelper: databaseHelper);
      await notiRepository.clearAllNotis();
    }

    // Reset notification provider state if available in context
    BuildContext? context =
        WidgetsBinding.instance.focusManager.primaryFocus?.context;
    if (context != null) {
      try {
        final notiProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        notiProvider.resetNotifications();
      } catch (e) {
        // Provider might not be available in this context
        print('Could not reset notification provider: $e');
      }
    }
    await prefs.clear();
    notifyListeners();
  }

  bool checkIfHavePage(String item) {
    return _pages.contains(item);
  }

  bool checkIfHaveService(String item) {
    return _services.contains(item);
  }

  // Update current subscription plan and notify listeners
  void updateSubscription(SubscriptionPlan? plan) {
    _currentUserPlan = plan;
    _isSubscribed = plan != null;
    notifyListeners();
  }
}
