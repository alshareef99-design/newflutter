class UploadedDocuments {
  final String id;

  final String name;

  final String size;
  final String date;
  final String print_format;
  final String pathUrl;
  final String field_name;

  UploadedDocuments({
    required this.id,
    required this.name,
    required this.size,
    required this.date,
    required this.print_format,
    required this.pathUrl,
    required this.field_name,
  });

  factory UploadedDocuments.fromJson(Map<String, dynamic> json) {
    return UploadedDocuments(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      size: json['size'] ?? "",
      date: json['date'] ?? "",
      print_format: json['print_format'] ?? "",
      pathUrl: json['url'] ?? "",
      field_name: json['field_name'] ?? "",
    );
  }
}
