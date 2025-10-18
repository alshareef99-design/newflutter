import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:lsc/Helper/api_helper.dart';
import 'dart:developer' as developer;

/// FCM Token Service
/// 
/// Manages Firebase Cloud Messaging tokens for push notifications.
/// Tokens are sent to backend so server can send targeted notifications.
class FCMTokenService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static bool _initialized = false;
  
  /// Initialize FCM and register token with backend
  /// 
  /// Call this after user login to ensure they receive notifications
  static Future<void> initializeFCM() async {
    if (_initialized) {
      developer.log('FCM already initialized', name: 'FCM');
      return;
    }
    
    try {
      developer.log('🔔 Initializing FCM...', name: 'FCM');
      
      // 1. Request notification permission
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        developer.log('✅ Notification permission granted', name: 'FCM');
        
        // 2. Get FCM token
        String? token = await _fcm.getToken();
        
        if (token != null) {
          developer.log('📱 FCM Token: ${token.substring(0, 20)}...', name: 'FCM');
          
          // 3. Send token to backend
          await _sendTokenToBackend(token);
          
          // 4. Listen for token refresh
          _fcm.onTokenRefresh.listen((newToken) {
            developer.log('🔄 FCM token refreshed', name: 'FCM');
            _sendTokenToBackend(newToken);
          });
          
          _initialized = true;
        } else {
          developer.log('⚠️ Failed to get FCM token', name: 'FCM');
        }
      } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
        developer.log('❌ Notification permission denied', name: 'FCM');
      } else {
        developer.log('⚠️ Notification permission not determined', name: 'FCM');
      }
      
    } catch (e) {
      developer.log('❌ FCM initialization error: $e', name: 'FCM', error: e);
    }
  }
  
  /// Send FCM token to backend
  static Future<void> _sendTokenToBackend(String token) async {
    try {
      final response = await ApiHelper.post(
        "/lsc_api.lsc_api.fcm.register_token",
        body: {
          'token': token,
          'device_type': 'Web', // Can be Android, iOS, or Web
        },
      );
      
      if (response['success'] == true) {
        developer.log('✅ FCM token sent to backend', name: 'FCM');
      } else {
        developer.log('⚠️ Backend did not confirm token registration', name: 'FCM');
      }
    } catch (e) {
      developer.log('❌ Failed to send FCM token to backend: $e', name: 'FCM', error: e);
    }
  }
  
  /// Delete FCM token from backend (call on logout)
  static Future<void> unregisterToken() async {
    try {
      String? token = await _fcm.getToken();
      
      if (token != null) {
        await ApiHelper.post(
          "/lsc_api.lsc_api.fcm.unregister_token",
          body: {'token': token},
        );
        
        // Delete token from Firebase
        await _fcm.deleteToken();
        
        _initialized = false;
        developer.log('✅ FCM token unregistered', name: 'FCM');
      }
    } catch (e) {
      developer.log('❌ Failed to unregister FCM token: $e', name: 'FCM', error: e);
    }
  }
  
  /// Get current FCM token
  static Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      developer.log('❌ Failed to get FCM token: $e', name: 'FCM', error: e);
      return null;
    }
  }
}
