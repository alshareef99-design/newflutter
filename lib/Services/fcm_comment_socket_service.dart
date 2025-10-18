import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lsc/Models/request_comment.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Real-time Comment Service using FCM (Firebase Cloud Messaging)
/// 
/// Architecture:
/// 1. Sign in to Firebase using backend's custom auth token
/// 2. Get FCM device token (linked to authenticated user)
/// 3. Listen to FCM push notifications for comment events
/// 4. Backend sends targeted FCM notifications to authenticated users
/// 5. Client receives notification and refetches comments from API
/// 
/// Uses Firebase Authentication + FCM for user-specific notifications
class FCMCommentSocketService {
  static final FCMCommentSocketService _instance = FCMCommentSocketService._internal();
  factory FCMCommentSocketService() => _instance;
  FCMCommentSocketService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Map<String, StreamController<List<RequestComment>>> _controllers = {};
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  bool _isInitialized = false;
  
  /// Initialize FCM with backend's Firebase custom auth token
  /// 
  /// This should be called after login with the firebase_token from backend.
  /// The token authenticates the user with Firebase, allowing targeted notifications.
  Future<void> initializeWithToken(String? backendFirebaseToken) async {
    if (_isInitialized) {
      developer.log('FCM already initialized for comments', name: 'CommentSocket');
      return;
    }
    
    try {
      developer.log('🔥 Initializing FCM for comment notifications...', name: 'CommentSocket');
      
      // Sign in to Firebase using backend's custom auth token
      if (backendFirebaseToken != null && backendFirebaseToken.isNotEmpty) {
        developer.log('🔐 Signing in to Firebase with backend token...', name: 'CommentSocket');
        
        try {
          final UserCredential userCredential = await _auth.signInWithCustomToken(backendFirebaseToken);
          developer.log('✅ Firebase Authentication successful', name: 'CommentSocket');
          developer.log('   User ID: ${userCredential.user?.uid}', name: 'CommentSocket');
        } catch (authError) {
          developer.log('⚠️ Firebase Auth failed: $authError', name: 'CommentSocket');
          developer.log('   Continuing without Firebase Auth...', name: 'CommentSocket');
        }
      } else {
        developer.log('⚠️ No backend Firebase token provided', name: 'CommentSocket');
      }
      
      // Request notification permission
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        developer.log('✅ FCM notification permission granted', name: 'CommentSocket');
        
        // Get FCM token for this device
        String? fcmToken = await _fcm.getToken();
        if (fcmToken != null) {
          developer.log('📱 Device FCM Token: ${fcmToken.substring(0, 20)}...', name: 'CommentSocket');
          
          // Store token in preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('device_fcm_token', fcmToken);
        }
        
        // Listen to foreground messages
        _foregroundSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          developer.log('📨 FCM notification received in foreground', name: 'CommentSocket');
          _handleCommentNotification(message);
        });
        
        // Listen to background messages that bring app to foreground
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          developer.log('📨 FCM notification opened app', name: 'CommentSocket');
          _handleCommentNotification(message);
        });
        
        _isInitialized = true;
        developer.log('✅ FCM initialized successfully', name: 'CommentSocket');
      } else {
        developer.log('⚠️ FCM notification permission denied', name: 'CommentSocket');
      }
      
    } catch (e) {
      developer.log('❌ FCM initialization failed: $e', name: 'CommentSocket', error: e);
    }
  }
  
  /// Register FCM device token with backend
  /// 
  /// Backend endpoint: POST /api/method/lsc_api.lsc_api.notification_token.create_notification_token
  /// Required params: token, user, device_type
  /// 
  /// Should be called after successful login.
  Future<void> registerDeviceTokenWithBackend() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final fcmToken = prefs.getString('device_fcm_token');
      if (fcmToken == null || fcmToken.isEmpty) {
        developer.log('⚠️ No FCM token available to register', name: 'CommentSocket');
        return;
      }
      
      final userJson = prefs.getString('user');
      if (userJson == null || userJson.isEmpty) {
        developer.log('⚠️ No user data available, skipping FCM registration', name: 'CommentSocket');
        return;
      }
      
      String? userEmail;
      try {
        final userData = jsonDecode(userJson);
        userEmail = userData['email'] ?? userData['username'] ?? userData['name'];
      } catch (e) {
        developer.log('⚠️ Failed to parse user data: $e', name: 'CommentSocket');
        return;
      }
      
      if (userEmail == null || userEmail.isEmpty) {
        developer.log('⚠️ User email not found, skipping FCM registration', name: 'CommentSocket');
        return;
      }
      
      String deviceType = 'Web';
      if (!kIsWeb) {
        if (Platform.isAndroid) {
          deviceType = 'Android';
        } else if (Platform.isIOS) {
          deviceType = 'iOS';
        }
      }
      
      developer.log('📤 Registering FCM token with backend', name: 'CommentSocket');
      developer.log('   User: $userEmail', name: 'CommentSocket');
      developer.log('   Device: $deviceType', name: 'CommentSocket');
      
      final response = await ServicesApis.createFCMToken(
        token: fcmToken,
        user: userEmail,
        deviceType: deviceType,
      );
      
      developer.log('✅ FCM token registered with backend', name: 'CommentSocket');
      developer.log('   Token ID: ${response['token_id']}', name: 'CommentSocket');
      
    } catch (e, stackTrace) {
      developer.log('❌ Failed to register FCM token: $e', 
        name: 'CommentSocket', 
        error: e, 
        stackTrace: stackTrace
      );
      // Don't throw - this is not critical for login
    }
  }
  
  /// Handle incoming FCM notification for comments
  /// 
  /// FCM sends two types of messages:
  /// 1. Notification messages - show alerts to users (message.notification != null)
  /// 2. Data messages - silent messages with custom data (message.data)
  /// 
  /// For real-time comment updates, backend should send DATA-ONLY messages:
  /// {
  ///   "data": {
  ///     "type": "new_comment",
  ///     "transaction_id": "REQ-001",
  ///     "comment_id": "COMM-123"
  ///   }
  /// }
  void _handleCommentNotification(RemoteMessage message) {
    try {
      developer.log('📨 FCM message received', name: 'CommentSocket');
      developer.log('  Message ID: ${message.messageId}', name: 'CommentSocket');
      developer.log('  Has notification: ${message.notification != null}', name: 'CommentSocket');
      developer.log('  Data payload: ${message.data}', name: 'CommentSocket');
      
      // Extract data payload
      final data = message.data;
      
      if (data.isEmpty) {
        developer.log('⚠️ Empty data payload, ignoring', name: 'CommentSocket');
        return;
      }
      
      final messageType = data['type']?.toString();
      final transactionId = data['transaction_id']?.toString();
      
      developer.log('📦 Type: $messageType, Transaction: $transactionId', name: 'CommentSocket');
      
      // Handle different message types
      if (messageType == 'new_comment' && transactionId != null) {
        developer.log('💬 New comment for transaction: $transactionId', name: 'CommentSocket');
        _refreshComments(transactionId);
      } else if (messageType == 'comment_updated' && transactionId != null) {
        developer.log('✏️ Comment updated for transaction: $transactionId', name: 'CommentSocket');
        _refreshComments(transactionId);
      } else if (messageType == 'comment_deleted' && transactionId != null) {
        developer.log('🗑️ Comment deleted for transaction: $transactionId', name: 'CommentSocket');
        _refreshComments(transactionId);
      } else {
        developer.log('⚠️ Unknown message type or missing transaction_id', name: 'CommentSocket');
      }
      
    } catch (e, stackTrace) {
      developer.log('❌ Error handling FCM message: $e', 
        name: 'CommentSocket', 
        error: e, 
        stackTrace: stackTrace
      );
    }
  }
  
  /// Refresh comments for a specific transaction
  /// 
  /// Called when FCM data message is received.
  /// Fetches latest comments from API and emits to stream.
  Future<void> _refreshComments(String transactionId) async {
    developer.log('🔄 Refreshing comments for transaction: $transactionId', name: 'CommentSocket');
    
    // Only refresh if we have active listeners for this transaction
    if (!_controllers.containsKey(transactionId)) {
      developer.log('⚠️ No active controller for $transactionId, skipping refresh', name: 'CommentSocket');
      return;
    }
    
    if (_controllers[transactionId]!.isClosed) {
      developer.log('⚠️ Controller for $transactionId is closed, skipping refresh', name: 'CommentSocket');
      return;
    }
    
    try {
      developer.log('📥 Fetching updated comments from API...', name: 'CommentSocket');
      final flatComments = await ServicesApis.getTransactionComments(transactionId);
      final hierarchicalComments = _buildHierarchy(flatComments, transactionId);
      
      _controllers[transactionId]!.add(hierarchicalComments);
      developer.log('✅ Comments refreshed: ${flatComments.length} total, ${hierarchicalComments.length} top-level', name: 'CommentSocket');
      
    } catch (e, stackTrace) {
      developer.log('❌ Error refreshing comments: $e', 
        name: 'CommentSocket', 
        error: e, 
        stackTrace: stackTrace
      );
      _controllers[transactionId]!.addError(e);
    }
  }
  
    /// Initialize from stored token (call on app start if user is logged in)
  Future<void> initializeFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final backendFirebaseToken = prefs.getString('firebase_token');
      
      developer.log('📋 Stored credentials:', name: 'CommentSocket');
      developer.log('  - Firebase Token: ${backendFirebaseToken != null ? "✅ Available" : "❌ Missing"}', name: 'CommentSocket');
      
      // Use the backend's Firebase token for authentication
      await initializeWithToken(backendFirebaseToken);
      
    } catch (e) {
      developer.log('❌ Failed to initialize from storage: $e', name: 'CommentSocket', error: e);
    }
  }
  
  /// Subscribe to real-time updates for a transaction
  /// 
  /// Flow:
  /// 1. Fetch initial comments from API (single source of truth)
  /// 2. Build hierarchical structure from API data
  /// 3. Emit initial comments to stream
  /// 4. When FCM notification received for this transaction:
  ///    - Refetch all comments from API
  ///    - Rebuild hierarchy
  ///    - Emit updated list to stream
  /// 
  /// [transactionId] - The transaction ID to listen to
  Stream<List<RequestComment>> subscribeToTransaction(String transactionId) {
    developer.log('📡 Subscribing to transaction: $transactionId', name: 'CommentSocket');
    
    // Create a stream controller for this transaction if it doesn't exist
    if (!_controllers.containsKey(transactionId)) {
      _controllers[transactionId] = StreamController<List<RequestComment>>.broadcast();
    }
    
    // Fetch initial comments
    _fetchAndEmitComments(transactionId);
    
    return _controllers[transactionId]!.stream;
  }
  
  /// Fetch comments from API and emit to stream
  Future<void> _fetchAndEmitComments(String transactionId) async {
    try {
      developer.log('📥 Fetching comments from API...', name: 'CommentSocket');
      final flatComments = await ServicesApis.getTransactionComments(transactionId);
      developer.log('✅ Fetched ${flatComments.length} comments', name: 'CommentSocket');
      
      final hierarchicalComments = _buildHierarchy(flatComments, transactionId);
      developer.log('🏗️ Built hierarchy: ${hierarchicalComments.length} top-level comments', name: 'CommentSocket');
      
      if (_controllers.containsKey(transactionId) && !_controllers[transactionId]!.isClosed) {
        _controllers[transactionId]!.add(hierarchicalComments);
      }
    } catch (e) {
      developer.log('❌ Error fetching comments: $e', name: 'CommentSocket', error: e);
      if (_controllers.containsKey(transactionId) && !_controllers[transactionId]!.isClosed) {
        _controllers[transactionId]!.addError(e);
      }
    }
  }
  
  /// Unsubscribe from transaction updates
  /// 
  /// Call this when leaving the transaction page.
  Future<void> unsubscribeFromTransaction(String transactionId) async {
    developer.log('📴 Unsubscribing from transaction: $transactionId', name: 'CommentSocket');
    
    // Close stream controller
    if (_controllers.containsKey(transactionId)) {
      await _controllers[transactionId]!.close();
      _controllers.remove(transactionId);
    }
    
    developer.log('✅ Unsubscribed from $transactionId', name: 'CommentSocket');
  }
  
  /// Clean up all subscriptions
  Future<void> dispose() async {
    developer.log('🧹 Cleaning up all subscriptions', name: 'CommentSocket');
    
    // Cancel FCM foreground listener
    await _foregroundSubscription?.cancel();
    _foregroundSubscription = null;
    
    // Close all stream controllers
    for (var controller in _controllers.values) {
      await controller.close();
    }
    _controllers.clear();
    
    _isInitialized = false;
  }
  
  /// Build hierarchical comment structure
  /// 
  /// Takes a flat list of comments and organizes them into a tree structure:
  /// - Top-level comments: parent_id == transactionId
  /// - Replies: parent_id == commentId (nested under parent comment)
  /// 
  /// [flatComments] - All comments in a flat list
  /// [transactionId] - The transaction ID to identify top-level comments
  /// 
  /// Returns a list of top-level comments with nested replies
  List<RequestComment> _buildHierarchy(List<RequestComment> flatComments, String transactionId) {
    // Create a map for quick lookup by comment name (string ID)
    final Map<String, RequestComment> commentMap = {};
    final List<RequestComment> topLevelComments = [];
    
    // First pass: Create map of all comments
    for (var comment in flatComments) {
      if (comment.name != null && comment.name!.isNotEmpty) {
        commentMap[comment.name!] = comment;
      }
    }
    
    // Second pass: Build hierarchy
    for (var comment in flatComments) {
      final parentId = comment.parentId;
      
      if (parentId == null || parentId == transactionId) {
        // This is a top-level comment (parent is transaction)
        topLevelComments.add(comment);
        developer.log('  📌 Top-level comment: ${comment.name}', name: 'CommentSocket');
      } else {
        // This is a reply to another comment
        if (commentMap.containsKey(parentId)) {
          final parentComment = commentMap[parentId]!;
          
          // Add this comment as a reply to its parent
          final updatedReplies = List<RequestComment>.from(parentComment.replies)..add(comment);
          final updatedParent = parentComment.copyWith(replies: updatedReplies);
          
          // Update the parent in the map
          commentMap[parentId] = updatedParent;
          
          developer.log('  💬 Reply added to comment ${parentId}: ${comment.name}', name: 'CommentSocket');
        } else {
          // Parent not found, treat as top-level
          developer.log('  ⚠️ Parent not found for comment ${comment.name}, treating as top-level', name: 'CommentSocket');
          topLevelComments.add(comment);
        }
      }
    }
    
    // Rebuild top-level comments list with updated nested replies
    final result = topLevelComments.map((comment) {
      if (comment.name != null && commentMap.containsKey(comment.name!)) {
        return commentMap[comment.name!]!;
      }
      return comment;
    }).toList();
    
    // Sort by creation date
    result.sort((a, b) => a.creation.compareTo(b.creation));
    
    return result;
  }
}
