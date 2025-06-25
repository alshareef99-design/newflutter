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
}
