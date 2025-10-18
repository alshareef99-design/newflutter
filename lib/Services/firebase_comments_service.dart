import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:lsc/Models/request_comment.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'dart:developer' as developer;

/// Firebase Comments Service
/// 
/// Provides real-time comment updates using Firebase Realtime Database.
/// 
/// Architecture Flow:
/// 1. Client posts comment → API (backend validates)
/// 2. Backend saves comment → Backend pushes to Firebase
/// 3. Firebase updates → All clients receive via socket
/// 
/// Important: Clients should NEVER push comments to Firebase directly!
/// Only read from Firebase for real-time updates.
/// The backend is responsible for writing to Firebase after validation.
class FirebaseCommentsService {
  static final FirebaseCommentsService _instance = FirebaseCommentsService._internal();
  factory FirebaseCommentsService() => _instance;
  FirebaseCommentsService._internal();

  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final Map<String, StreamSubscription> _subscriptions = {};

  /// Listen to real-time comment updates for a specific transaction
  /// 
  /// This uses a hybrid approach:
  /// 1. Initial data is fetched from API
  /// 2. Firebase Realtime Database provides real-time updates for new comments
  /// 
  /// [transactionId] - The transaction/request ID to listen to
  /// 
  /// Returns a stream that:
  /// - First emits data from API call
  /// - Then listens to Firebase for real-time updates (if permissions allow)
  Stream<List<RequestComment>> listenToCommentsWithAPI(String transactionId) async* {
    // Step 1: Fetch initial data from API
    developer.log('Step 1: Fetching initial comments from API for $transactionId', name: 'FirebaseComments');
    
    List<RequestComment> lastKnownComments = [];
    
    try {
      final apiComments = await ServicesApis.getTransactionComments(transactionId);
      developer.log('API returned ${apiComments.length} comments', name: 'FirebaseComments');
      
      lastKnownComments = apiComments;
      
      // Emit initial API data
      yield apiComments;
      
      // Try to sync to Firebase for future real-time updates (may fail due to permissions)
      try {
        await syncCommentsToFirebase(transactionId, apiComments);
        developer.log('✅ Synced API comments to Firebase', name: 'FirebaseComments');
      } catch (syncError) {
        developer.log('⚠️ Could not sync to Firebase (permissions): $syncError', name: 'FirebaseComments');
        // Continue without Firebase sync - API-only mode
      }
    } catch (e) {
      developer.log('❌ Error fetching from API: $e', name: 'FirebaseComments');
      yield []; // Emit empty list on error
      return; // Stop here if API fails
    }
    
    // Step 2: Try to listen to Firebase for real-time updates
    developer.log('Step 2: Attempting to listen to Firebase for real-time updates', name: 'FirebaseComments');
    
    final commentsRef = _database.child('comments').child(transactionId);
    
    try {
      await for (final event in commentsRef.onValue) {
        try {
          final snapshot = event.snapshot;
          
          if (snapshot.exists && snapshot.value != null) {
            developer.log('📡 Firebase: Real-time update received for $transactionId', name: 'FirebaseComments');
            
            final data = snapshot.value;
            List<RequestComment> comments = [];
            
            if (data is Map) {
              // Convert Firebase data to RequestComment objects
              data.forEach((key, value) {
                if (value is Map) {
                  try {
                    final comment = RequestComment.fromJson(Map<String, dynamic>.from(value));
                    comments.add(comment);
                  } catch (e) {
                    developer.log('Error parsing comment: $e', name: 'FirebaseComments');
                  }
                }
              });
            }
            
            // Sort by creation date (newest first)
            comments.sort((a, b) => b.creation.compareTo(a.creation));
            
            developer.log('✅ Emitting ${comments.length} comments from Firebase', name: 'FirebaseComments');
            lastKnownComments = comments;
            yield comments;
          } else {
            // No data in Firebase, keep emitting last known state
            developer.log('ℹ️ Firebase has no data, using last known comments', name: 'FirebaseComments');
          }
        } catch (e) {
          developer.log('⚠️ Error processing Firebase update: $e', name: 'FirebaseComments');
          // Continue listening despite error
        }
      }
    } catch (firebaseError) {
      // Firebase permissions error or connection error
      if (firebaseError.toString().contains('permission-denied') || 
          firebaseError.toString().contains('permission_denied')) {
        developer.log('⚠️ Firebase permissions denied. Running in API-only mode.', name: 'FirebaseComments');
        developer.log('ℹ️ To enable real-time updates, configure Firebase Realtime Database rules.', name: 'FirebaseComments');
      } else {
        developer.log('⚠️ Firebase connection error: $firebaseError', name: 'FirebaseComments');
      }
      
      // Keep the stream alive but only emit when we have new data from API
      // The app will continue to work in API-only mode
      // Don't re-throw - gracefully degrade to API-only mode
    }
  }

  /// Legacy method - Listen only to Firebase (no API call)
  /// Use listenToCommentsWithAPI for the hybrid approach
  Stream<List<RequestComment>> listenToComments(String transactionId) {
    final commentsRef = _database.child('comments').child(transactionId);
    
    return commentsRef.onValue.asyncMap((event) async {
      try {
        // First, try to get comments from Firebase
        final snapshot = event.snapshot;
        
        if (snapshot.exists && snapshot.value != null) {
          developer.log('Firebase: Comments found for $transactionId', name: 'FirebaseComments');
          
          final data = snapshot.value;
          List<RequestComment> comments = [];
          
          if (data is Map) {
            // Convert Firebase data to RequestComment objects
            data.forEach((key, value) {
              if (value is Map) {
                try {
                  final comment = RequestComment.fromJson(Map<String, dynamic>.from(value));
                  comments.add(comment);
                } catch (e) {
                  developer.log('Error parsing comment: $e', name: 'FirebaseComments');
                }
              }
            });
          }
          
          // Sort by creation date (newest first)
          comments.sort((a, b) => b.creation.compareTo(a.creation));
          return comments;
        } else {
          // No comments in Firebase yet, fetch from API and sync to Firebase
          developer.log('Firebase: No comments found, fetching from API', name: 'FirebaseComments');
          final apiComments = await ServicesApis.getTransactionComments(transactionId);
          
          // Sync API comments to Firebase
          await syncCommentsToFirebase(transactionId, apiComments);
          
          return apiComments;
        }
      } catch (e) {
        developer.log('Error in listenToComments: $e', name: 'FirebaseComments');
        
        // Fallback to API if Firebase fails
        try {
          return await ServicesApis.getTransactionComments(transactionId);
        } catch (apiError) {
          developer.log('API fallback also failed: $apiError', name: 'FirebaseComments');
          return [];
        }
      }
    });
  }

  /// Sync comments from API to Firebase
  /// 
  /// This is called after posting a new comment or when Firebase doesn't have data
  Future<void> syncCommentsToFirebase(String transactionId, List<RequestComment> comments) async {
    try {
      final commentsRef = _database.child('comments').child(transactionId);
      
      // Convert comments to a map for Firebase
      final commentsMap = <String, dynamic>{};
      for (var i = 0; i < comments.length; i++) {
        final comment = comments[i];
        commentsMap['comment_$i'] = {
          'name': comment.name,
          'creation': comment.creation,
          'comment_type': comment.commentType,
          'content': comment.content,
          'owner': comment.owner,
          'comment_by': comment.commentBy,
          'parent_id': comment.parentId,
        };
      }
      
      await commentsRef.set(commentsMap);
      developer.log('Successfully synced ${comments.length} comments to Firebase', name: 'FirebaseComments');
    } catch (e) {
      developer.log('Error syncing comments to Firebase: $e', name: 'FirebaseComments');
      // Don't throw - syncing is optional, main functionality still works via API
    }
  }

  /// Add a single comment to Firebase (called after API post succeeds)
  Future<void> addCommentToFirebase(String transactionId, RequestComment comment) async {
    try {
      final commentsRef = _database.child('comments').child(transactionId);
      
      // Get current comments count to generate a unique key
      final snapshot = await commentsRef.get();
      int commentCount = 0;
      
      if (snapshot.exists && snapshot.value is Map) {
        commentCount = (snapshot.value as Map).length;
      }
      
      // Add the new comment
      await commentsRef.child('comment_$commentCount').set({
        'name': comment.name,
        'creation': comment.creation,
        'comment_type': comment.commentType,
        'content': comment.content,
        'owner': comment.owner,
        'comment_by': comment.commentBy,
        'parent_id': comment.parentId,
      });
      
      developer.log('Added new comment to Firebase', name: 'FirebaseComments');
    } catch (e) {
      developer.log('Error adding comment to Firebase: $e', name: 'FirebaseComments');
      // Don't throw - adding to Firebase is optional
    }
  }

  /// Trigger a refresh by updating a timestamp in Firebase
  /// This can be called after a comment is posted via API
  Future<void> triggerCommentsRefresh(String transactionId) async {
    try {
      final refreshRef = _database.child('comments_refresh').child(transactionId);
      await refreshRef.set({
        'timestamp': DateTime.now().toIso8601String(),
      });
      developer.log('Triggered comments refresh', name: 'FirebaseComments');
    } catch (e) {
      developer.log('Error triggering refresh: $e', name: 'FirebaseComments');
    }
  }

  /// Stop listening to a specific transaction's comments
  void stopListening(String transactionId) {
    _subscriptions[transactionId]?.cancel();
    _subscriptions.remove(transactionId);
  }

  /// Stop all active listeners
  void stopAllListeners() {
    for (var subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  /// Manually fetch comments from API and sync to Firebase
  Future<List<RequestComment>> fetchAndSyncComments(String transactionId) async {
    try {
      final comments = await ServicesApis.getTransactionComments(transactionId);
      await syncCommentsToFirebase(transactionId, comments);
      return comments;
    } catch (e) {
      developer.log('Error in fetchAndSyncComments: $e', name: 'FirebaseComments');
      rethrow;
    }
  }
}
