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
      title: json['title'] ?? json['name'], // Fallback to name if title is null
      creation: json['creation'],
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
