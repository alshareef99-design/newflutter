import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:lsc/Models/request_comment.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';

/// Real-time Comment Service using Socket.IO WebSocket
/// 
/// Architecture:
/// 1. Connect to Frappe Socket.IO server using socket_url and socket_token from login
/// 2. Subscribe to specific document events (transaction comments)
/// 3. Receive real-time updates when comments are added
/// 4. Fetch initial comments from API
/// 5. Auto-refresh when socket event received
class SocketCommentService {
  static final SocketCommentService _instance = SocketCommentService._internal();
  factory SocketCommentService() => _instance;
  SocketCommentService._internal();

  IO.Socket? _socket;
  final Map<String, StreamController<List<RequestComment>>> _controllers = {};
  bool _isInitialized = false;
  String? _socketUrl;
  String? _socketToken;
  
  /// Initialize Socket.IO connection with backend socket credentials
  /// 
  /// [socketUrl] - WebSocket URL from backend (e.g., "wss://backend.com")
  /// [socketToken] - Authentication token for socket connection
  Future<void> initializeWithToken(String? socketUrl, String? socketToken) async {
    if (_isInitialized && _socket != null && _socket!.connected) {
      developer.log('✅ Socket already connected', name: 'SocketComment');
      return;
    }
    
    if (socketUrl == null || socketToken == null) {
      developer.log('⚠️ Missing socket credentials', name: 'SocketComment');
      return;
    }
    
    try {
      _socketUrl = socketUrl;
      _socketToken = socketToken;
      
      developer.log('🔌 Connecting to Socket.IO: $socketUrl', name: 'SocketComment');
      
      // Configure Socket.IO client
      _socket = IO.io(
        socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket', 'polling']) // Try websocket first, fallback to polling
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionDelay(1000)
            .setReconnectionAttempts(5)
            .setAuth({
              'token': socketToken,
            })
            .setExtraHeaders({
              'Authorization': 'token $socketToken',
            })
            .build(),
      );
      
      // Connection event handlers
      _socket!.onConnect((_) {
        developer.log('✅ Socket.IO connected successfully', name: 'SocketComment');
        _isInitialized = true;
      });
      
      _socket!.onConnectError((error) {
        developer.log('❌ Socket connection error: $error', name: 'SocketComment');
      });
      
      _socket!.onDisconnect((_) {
        developer.log('⚠️ Socket disconnected', name: 'SocketComment');
        _isInitialized = false;
      });
      
      _socket!.onReconnect((_) {
        developer.log('🔄 Socket reconnected', name: 'SocketComment');
        _isInitialized = true;
        // Re-subscribe to all active transactions
        _resubscribeAll();
      });
      
      _socket!.onError((error) {
        developer.log('❌ Socket error: $error', name: 'SocketComment');
      });
      
      // Listen for doc_update events (Frappe's real-time update event)
      _socket!.on('doc_update', (data) {
        developer.log('📨 Received doc_update event: $data', name: 'SocketComment');
        _handleDocUpdate(data);
      });
      
      // Store credentials for reconnection
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('socket_url', socketUrl);
      await prefs.setString('socket_token', socketToken);
      
      developer.log('✅ Socket.IO client configured', name: 'SocketComment');
      
    } catch (e, stackTrace) {
      developer.log('❌ Socket initialization failed: $e', 
        name: 'SocketComment', 
        error: e, 
        stackTrace: stackTrace
      );
    }
  }
  
  /// Initialize from stored credentials (call on app start if user is logged in)
  Future<void> initializeFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final socketUrl = prefs.getString('socket_url');
      final socketToken = prefs.getString('socket_token');
      
      await initializeWithToken(socketUrl, socketToken);
      
    } catch (e) {
      developer.log('❌ Failed to initialize from storage: $e', name: 'SocketComment', error: e);
    }
  }
  
  /// Handle document update events from Socket.IO
  void _handleDocUpdate(dynamic data) {
    try {
      // Frappe sends doc_update with structure: { doctype: "Comment", name: "...", ... }
      // or { doc: {...} }
      
      if (data is Map) {
        String? doctype = data['doctype']?.toString();
        String? docname = data['name']?.toString();
        
        // Check if this is a comment update
        if (doctype == 'Comment') {
          developer.log('💬 Comment update detected for: $docname', name: 'SocketComment');
          
          // Extract transaction ID from comment reference
          // Frappe comments have reference_doctype and reference_name fields
          String? refDoctype = data['reference_doctype']?.toString();
          String? refName = data['reference_name']?.toString();
          
          if (refName != null) {
            _refreshComments(refName);
          }
        }
        
        // Also check if doc is embedded
        if (data['doc'] is Map) {
          Map doc = data['doc'];
          String? refName = doc['reference_name']?.toString();
          if (refName != null) {
            _refreshComments(refName);
          }
        }
      }
      
    } catch (e) {
      developer.log('❌ Error handling doc_update: $e', name: 'SocketComment', error: e);
    }
  }
  
  /// Refresh comments for a specific transaction
  Future<void> _refreshComments(String transactionId) async {
    developer.log('🔄 Refreshing comments for transaction: $transactionId', name: 'SocketComment');
    
    if (_controllers.containsKey(transactionId) && !_controllers[transactionId]!.isClosed) {
      try {
        final flatComments = await ServicesApis.getTransactionComments(transactionId);
        final hierarchicalComments = _buildHierarchy(flatComments, transactionId);
        _controllers[transactionId]!.add(hierarchicalComments);
        developer.log('✅ Comments refreshed: ${flatComments.length} total', name: 'SocketComment');
      } catch (e) {
        developer.log('❌ Error refreshing comments: $e', name: 'SocketComment', error: e);
        _controllers[transactionId]!.addError(e);
      }
    }
  }
  
  /// Re-subscribe to all active transactions after reconnection
  void _resubscribeAll() {
    developer.log('🔄 Re-subscribing to ${_controllers.length} transactions', name: 'SocketComment');
    
    for (String transactionId in _controllers.keys) {
      if (!_controllers[transactionId]!.isClosed) {
        _subscribeToDoc(transactionId);
      }
    }
  }
  
  /// Subscribe to a specific document in Frappe Socket.IO
  void _subscribeToDoc(String transactionId) {
    if (_socket == null || !_socket!.connected) {
      developer.log('⚠️ Cannot subscribe: socket not connected', name: 'SocketComment');
      return;
    }
    
    try {
      // Frappe Socket.IO subscription format
      // Subscribe to "doc:{doctype}:{name}" room
      developer.log('📡 Subscribing to doc updates for: $transactionId', name: 'SocketComment');
      
      // Subscribe to the transaction document
      _socket!.emit('doc_subscribe', {
        'doctype': 'Request', // or your transaction doctype
        'docname': transactionId,
      });
      
      // Also subscribe to comments for this transaction
      _socket!.emit('doc_subscribe', {
        'doctype': 'Comment',
        'filters': {
          'reference_name': transactionId,
        }
      });
      
      developer.log('✅ Subscribed to updates for: $transactionId', name: 'SocketComment');
      
    } catch (e) {
      developer.log('❌ Error subscribing to doc: $e', name: 'SocketComment', error: e);
    }
  }
  
  /// Unsubscribe from a specific document
  void _unsubscribeFromDoc(String transactionId) {
    if (_socket == null || !_socket!.connected) {
      return;
    }
    
    try {
      developer.log('📡 Unsubscribing from: $transactionId', name: 'SocketComment');
      
      _socket!.emit('doc_unsubscribe', {
        'doctype': 'Request',
        'docname': transactionId,
      });
      
    } catch (e) {
      developer.log('❌ Error unsubscribing from doc: $e', name: 'SocketComment', error: e);
    }
  }
  
  /// Subscribe to real-time updates for a transaction
  /// 
  /// Flow:
  /// 1. Fetch initial comments from API
  /// 2. Subscribe to Socket.IO events for this transaction
  /// 3. When socket event received → refetch from API → emit to stream
  /// 
  /// [transactionId] - The transaction ID to listen to
  Stream<List<RequestComment>> subscribeToTransaction(String transactionId) {
    developer.log('📡 Subscribing to transaction: $transactionId', name: 'SocketComment');
    
    // Create stream controller if it doesn't exist
    if (!_controllers.containsKey(transactionId)) {
      _controllers[transactionId] = StreamController<List<RequestComment>>.broadcast(
        onListen: () {
          developer.log('👂 Listener added for: $transactionId', name: 'SocketComment');
          _subscribeToDoc(transactionId);
          _loadInitialComments(transactionId);
        },
        onCancel: () {
          developer.log('👋 Last listener removed for: $transactionId', name: 'SocketComment');
          // Don't close controller immediately - keep it for potential re-subscription
        },
      );
    }
    
    return _controllers[transactionId]!.stream;
  }
  
  /// Load initial comments for a transaction
  Future<void> _loadInitialComments(String transactionId) async {
    try {
      developer.log('📥 Fetching initial comments for: $transactionId', name: 'SocketComment');
      
      final flatComments = await ServicesApis.getTransactionComments(transactionId);
      final hierarchicalComments = _buildHierarchy(flatComments, transactionId);
      
      if (_controllers.containsKey(transactionId) && !_controllers[transactionId]!.isClosed) {
        _controllers[transactionId]!.add(hierarchicalComments);
        developer.log('✅ Initial comments loaded: ${flatComments.length} total', name: 'SocketComment');
      }
      
    } catch (e) {
      developer.log('❌ Error loading initial comments: $e', name: 'SocketComment', error: e);
      if (_controllers.containsKey(transactionId) && !_controllers[transactionId]!.isClosed) {
        _controllers[transactionId]!.addError(e);
      }
    }
  }
  
  /// Unsubscribe from transaction updates
  void unsubscribeFromTransaction(String transactionId) {
    developer.log('📴 Unsubscribing from transaction: $transactionId', name: 'SocketComment');
    
    _unsubscribeFromDoc(transactionId);
    
    if (_controllers.containsKey(transactionId)) {
      _controllers[transactionId]!.close();
      _controllers.remove(transactionId);
    }
  }
  
  /// Build hierarchical comment structure from flat list
  List<RequestComment> _buildHierarchy(List<RequestComment> flatComments, String transactionId) {
    // Separate parent comments from replies
    final Map<String, RequestComment> commentMap = {};
    final List<RequestComment> rootComments = [];
    
    // First pass: create map of all comments
    for (var comment in flatComments) {
      commentMap[comment.name ?? ''] = comment;
      comment.replies = []; // Initialize replies list
    }
    
    // Second pass: build hierarchy
    for (var comment in flatComments) {
      if (comment.commentBy == null || comment.commentBy!.isEmpty) {
        // This is a root comment
        rootComments.add(comment);
      } else {
        // This is a reply - add to parent's replies
        final parent = commentMap[comment.commentBy];
        if (parent != null) {
          parent.replies ??= [];
          parent.replies!.add(comment);
        } else {
          // Parent not found, treat as root
          rootComments.add(comment);
        }
      }
    }
    
    // Sort by creation date (newest first)
    rootComments.sort((a, b) {
      if (a.creation == null || b.creation == null) return 0;
      return b.creation!.compareTo(a.creation!);
    });
    
    // Sort replies within each comment
    for (var comment in rootComments) {
      if (comment.replies != null && comment.replies!.isNotEmpty) {
        comment.replies!.sort((a, b) {
          if (a.creation == null || b.creation == null) return 0;
          return a.creation!.compareTo(b.creation!); // Oldest first for replies
        });
      }
    }
    
    return rootComments;
  }
  
  /// Check if socket is connected
  bool get isConnected => _socket != null && _socket!.connected;
  
  /// Get connection status
  String get connectionStatus {
    if (_socket == null) return 'Not initialized';
    if (_socket!.connected) return 'Connected';
    return 'Disconnected';
  }
  
  /// Manually refresh comments for a transaction (useful for testing)
  Future<void> manualRefresh(String transactionId) async {
    await _refreshComments(transactionId);
  }
  
  /// Disconnect socket and cleanup
  Future<void> disconnect() async {
    developer.log('👋 Disconnecting socket', name: 'SocketComment');
    
    // Close all stream controllers
    for (var controller in _controllers.values) {
      if (!controller.isClosed) {
        controller.close();
      }
    }
    _controllers.clear();
    
    // Disconnect socket
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isInitialized = false;
    
    // Clear stored credentials
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('socket_url');
    await prefs.remove('socket_token');
  }
}
