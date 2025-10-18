class RequestComment {
  final String? name; // Unique comment identifier from API (e.g., 'avs4se4fd9')
  final String creation;
  final String? commentType;
  final String? content;
  final String? owner; // Email address
  final String? commentBy; // Display name (e.g., 'عمر الشريف', 'Assist')
  final String? parentId; // Can be transaction_id (reference_name) or comment_id
  final List<RequestComment> replies; // Nested replies

  RequestComment({
    this.name,
    required this.creation,
    this.commentType,
    this.content,
    this.owner,
    this.commentBy,
    this.parentId,
    this.replies = const [],
  });

  factory RequestComment.fromJson(Map<String, dynamic> json) {
    return RequestComment(
      name: json['name']?.toString() ?? "",
      creation: json['creation'] ?? "",
      commentType: json['comment_type'] ?? "",
      content: json['content'] ?? "",
      owner: json['owner'] ?? "",
      commentBy: json['comment_by'] ?? json['owner'] ?? "",
      parentId: json['reference_name']?.toString() ?? json['parent_id']?.toString(),
      replies: [], // Replies will be built in service layer
    );
  }

  /// Create RequestComment from Firestore document
  factory RequestComment.fromFirestore(Map<String, dynamic> data) {
    return RequestComment(
      name: data['name']?.toString() ?? "",
      creation: data['creation'] ?? "",
      commentType: data['comment_type'] ?? data['commentType'] ?? "",
      content: data['content'] ?? "",
      owner: data['owner'] ?? "",
      commentBy: data['comment_by'] ?? data['commentBy'] ?? data['owner'] ?? "",
      parentId: data['parent_id']?.toString(),
      replies: [],
    );
  }

  /// Convert RequestComment to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'creation': creation,
      'comment_type': commentType,
      'content': content,
      'owner': owner,
      'comment_by': commentBy,
      'parent_id': parentId,
      'timestamp': DateTime.now().millisecondsSinceEpoch, // For ordering
    };
  }

  /// Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'creation': creation,
      'comment_type': commentType,
      'content': content,
      'owner': owner,
      'comment_by': commentBy,
      'parent_id': parentId,
    };
  }
  
  /// Create a copy with updated replies
  RequestComment copyWith({
    String? name,
    String? creation,
    String? commentType,
    String? content,
    String? owner,
    String? commentBy,
    String? parentId,
    List<RequestComment>? replies,
  }) {
    return RequestComment(
      name: name ?? this.name,
      creation: creation ?? this.creation,
      commentType: commentType ?? this.commentType,
      content: content ?? this.content,
      owner: owner ?? this.owner,
      commentBy: commentBy ?? this.commentBy,
      parentId: parentId ?? this.parentId,
      replies: replies ?? this.replies,
    );
  }
}
