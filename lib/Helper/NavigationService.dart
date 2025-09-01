import 'package:flutter/material.dart';

class NavigationService {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
}

BuildContext get kContext => NavigationService.navigatorKey.currentContext!;
BuildContext get kContextScaffold => NavigationService.scaffoldMessengerKey.currentContext!;