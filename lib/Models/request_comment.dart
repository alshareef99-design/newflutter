class RequestComment {
  final int? id;
  final String creation;
  final String? commentType;
  final String? content;
  final String? owner;

  RequestComment({
    this.id,
    required this.creation,
    this.commentType,
    this.content,
    this.owner,
  });

  factory RequestComment.fromJson(Map<String, dynamic> json) {
    return RequestComment(
      id: json['id'] ?? 0,
      creation: json['creation']??"",
      commentType: json['comment_type']??"",
      content: json['content']??"",
      owner: json['owner']??"",
    );
  }

  /// Create RequestComment from Firestore document
  factory RequestComment.fromFirestore(Map<String, dynamic> data) {
    return RequestComment(
      id: data['id'] ?? 0,
      creation: data['creation'] ?? "",
      commentType: data['comment_type'] ?? data['commentType'] ?? "",
      content: data['content'] ?? "",
      owner: data['owner'] ?? "",
    );
  }

  /// Convert RequestComment to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'creation': creation,
      'comment_type': commentType,
      'content': content,
      'owner': owner,
      'timestamp': DateTime.now().millisecondsSinceEpoch, // For ordering
    };
  }

  /// Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creation': creation,
      'comment_type': commentType,
      'content': content,
      'owner': owner,
    };
  }
}
