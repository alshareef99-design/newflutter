import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Service for managing global navigation and context access
/// Compatible with GoRouter for deep linking support
class NavigationService {
  // This navigatorKey will be set by the AppRouter
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  
  /// Initialize the navigator key (called by AppRouter)
  static void setNavigatorKey(GlobalKey<NavigatorState> key) {
    navigatorKey = key;
  }
  
  /// Navigate to a route by path
  static void navigateTo(String path, {Map<String, dynamic>? queryParams}) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      if (queryParams != null && queryParams.isNotEmpty) {
        final uri = Uri(path: path, queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())));
        context.go(uri.toString());
      } else {
        context.go(path);
      }
    }
  }
  
  /// Navigate to a named route
  static void navigateToNamed(String name, {Map<String, dynamic>? queryParams}) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      if (queryParams != null && queryParams.isNotEmpty) {
        context.goNamed(name, queryParameters: queryParams);
      } else {
        context.goNamed(name);
      }
    }
  }
  
  /// Go back to previous route
  static void goBack() {
    final context = navigatorKey.currentContext;
    if (context != null && context.canPop()) {
      context.pop();
    }
  }
  
  /// Push a new route (for dialog-like navigation)
  static void push(String path) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      context.push(path);
    }
  }
  
  /// Replace current route
  static void replace(String path) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      context.pushReplacement(path);
    }
  }
}

/// Safe getter for BuildContext - returns null if not available
BuildContext? get kContextSafe => NavigationService.navigatorKey.currentContext;

/// Getter for BuildContext - throws if not available (use with caution)
BuildContext get kContext {
  final context = NavigationService.navigatorKey.currentContext;
  if (context == null) {
    throw StateError('NavigationService.navigatorKey.currentContext is null. Make sure the app has finished initializing.');
  }
  return context;
}

BuildContext get kContextScaffold => NavigationService.scaffoldMessengerKey.currentContext!;

