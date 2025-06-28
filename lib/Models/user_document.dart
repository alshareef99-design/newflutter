class UserDocument {
  final String name;
  final String? title;
  final String? creation;
  // Add other relevant fields based on API response if available

  UserDocument({
    required this.name,
    this.title,
    this.creation,
  });

  factory UserDocument.fromJson(Map<String, dynamic> json) {
    return UserDocument(
      name: json['name'],
      title: json['field_name'] ??
          json['title'] ??
          json['name'], // Fallback to name
      creation: json['creation'] ?? json['date'],
    );
  }
}

class UserDocumentContent {
  final String content;

  UserDocumentContent({required this.content});

  factory UserDocumentContent.fromJson(Map<String, dynamic> json) {
    // Assuming the content is in a specific key, e.g., 'content' or 'template'
    return UserDocumentContent(
      content: json['content'] ?? json['template'] ?? '',
    );
  }
}
