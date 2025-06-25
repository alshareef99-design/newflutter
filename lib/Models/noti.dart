class Noti {
  final String name;
  final String owner;
  final String subject;
  final String type;
  final String documentType;
  final String documentName;
  final String creation;
  bool isRead;

  Noti({
    required this.name,
    required this.owner,
    required this.subject,
    required this.type,
    required this.documentType,
    required this.documentName,
    required this.creation,
    this.isRead = false,
  });

  factory Noti.fromJson(Map<String, dynamic> json) {
    return Noti(
      name: json['name'] ?? "",
      owner: json['owner'] ?? "",
      subject: json['subject'] ?? "",
      type: json['type'] ?? "",
      documentType: json['document_type'] ?? "",
      documentName: json['document_name'] ?? "",
      creation: json['creation'] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'owner': owner,
      'subject': subject,
      'type': type,
      'documentType': documentType,
      'documentName': documentName,
      'creation': creation,
      'isRead': isRead ? 1 : 0,
    };
  }
}