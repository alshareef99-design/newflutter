import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lsc/Models/request_comment.dart';
import 'dart:developer' as developer;

/// Firebase Comment Service
/// 
/// Provides real-time comment synchronization using Firestore.
/// Comments are stored per transaction/request in a structure:
/// /transactions/{transactionId}/comments/{commentId}
class FirebaseCommentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get a real-time stream of comments for a specific transaction
  /// 
  /// Returns a Stream that emits a list of comments whenever there's a change
  /// in Firestore. Comments are automatically sorted by creation date.
  Stream<List<RequestComment>> getCommentsStream(String transactionId) {
    developer.log(
      'Setting up real-time stream for transaction: $transactionId',
      name: 'FIREBASE_COMMENTS',
    );

    return _firestore
        .collection('transactions')
        .doc(transactionId)
        .collection('comments')
        .orderBy('creation', descending: false)
        .snapshots()
        .map((snapshot) {
      developer.log(
        'Received ${snapshot.docs.length} comments from Firebase',
        name: 'FIREBASE_COMMENTS',
      );

      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Add the document ID to the data for reference (use 'name' instead of 'id')
        if (!data.containsKey('name') || data['name'] == null || data['name'] == '') {
          data['name'] = doc.id;
        }
        return RequestComment.fromFirestore(data);
      }).toList();
    });
  }

  /// Add a new comment to Firebase
  /// 
  /// This method is called after successfully posting a comment to the backend.
  /// It adds the comment to Firestore for real-time synchronization.
  Future<void> addComment(
    String transactionId,
    RequestComment comment,
  ) async {
    try {
      developer.log(
        'Adding comment to Firebase for transaction: $transactionId',
        name: 'FIREBASE_COMMENTS',
      );

      await _firestore
          .collection('transactions')
          .doc(transactionId)
          .collection('comments')
          .add(comment.toMap());

      developer.log(
        'Comment successfully added to Firebase',
        name: 'FIREBASE_COMMENTS',
      );
    } catch (e) {
      developer.log(
        'Error adding comment to Firebase: $e',
        name: 'FIREBASE_COMMENTS',
        error: e,
      );
      rethrow;
    }
  }

  /// Sync comments from backend to Firebase
  /// 
  /// This method fetches comments from the backend API and syncs them to Firebase.
  /// Used for initial load or when refreshing comments.
  Future<void> syncCommentsFromBackend(
    String transactionId,
    List<RequestComment> backendComments,
  ) async {
    try {
      developer.log(
        'Syncing ${backendComments.length} comments from backend to Firebase',
        name: 'FIREBASE_COMMENTS',
      );

      final batch = _firestore.batch();
      final commentsRef = _firestore
          .collection('transactions')
          .doc(transactionId)
          .collection('comments');

      // Get existing comments
      final existingDocs = await commentsRef.get();
      final existingIds = existingDocs.docs.map((doc) => doc.id).toSet();

      // Add or update comments
      for (var comment in backendComments) {
        // Use creation timestamp as document ID for consistency
        final docId = comment.creation.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
        
        if (!existingIds.contains(docId)) {
          batch.set(
            commentsRef.doc(docId),
            comment.toMap(),
          );
        }
      }

      await batch.commit();

      developer.log(
        'Successfully synced comments to Firebase',
        name: 'FIREBASE_COMMENTS',
      );
    } catch (e) {
      developer.log(
        'Error syncing comments to Firebase: $e',
        name: 'FIREBASE_COMMENTS',
        error: e,
      );
      // Don't rethrow - we don't want to break the app if Firebase sync fails
    }
  }

  /// Delete a comment from Firebase
  /// 
  /// Used when a comment is deleted from the backend
  Future<void> deleteComment(
    String transactionId,
    String commentId,
  ) async {
    try {
      developer.log(
        'Deleting comment $commentId from Firebase',
        name: 'FIREBASE_COMMENTS',
      );

      await _firestore
          .collection('transactions')
          .doc(transactionId)
          .collection('comments')
          .doc(commentId)
          .delete();

      developer.log(
        'Comment successfully deleted from Firebase',
        name: 'FIREBASE_COMMENTS',
      );
    } catch (e) {
      developer.log(
        'Error deleting comment from Firebase: $e',
        name: 'FIREBASE_COMMENTS',
        error: e,
      );
      rethrow;
    }
  }

  /// Clear all comments for a transaction
  /// 
  /// Useful for cleanup or testing
  Future<void> clearComments(String transactionId) async {
    try {
      developer.log(
        'Clearing all comments for transaction: $transactionId',
        name: 'FIREBASE_COMMENTS',
      );

      final snapshot = await _firestore
          .collection('transactions')
          .doc(transactionId)
          .collection('comments')
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      developer.log(
        'Successfully cleared all comments',
        name: 'FIREBASE_COMMENTS',
      );
    } catch (e) {
      developer.log(
        'Error clearing comments from Firebase: $e',
        name: 'FIREBASE_COMMENTS',
        error: e,
      );
      rethrow;
    }
  }

  /// Get comment count for a transaction
  /// 
  /// Returns the total number of comments
  Future<int> getCommentCount(String transactionId) async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .doc(transactionId)
          .collection('comments')
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      developer.log(
        'Error getting comment count: $e',
        name: 'FIREBASE_COMMENTS',
        error: e,
      );
      return 0;
    }
  }
}
