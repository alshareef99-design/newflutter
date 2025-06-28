class Ticket {
  final String name;
  final String subject;
  final String status;
  final String priority;
  final String description;
  final String? inquiryType;

  Ticket(
      {required this.name,
      required this.subject,
      required this.status,
      required this.priority,
      required this.description,
      this.inquiryType});

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      name: json['name'] ?? '',
      subject: json['subject'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      description: json['description'] ?? '',
      inquiryType: json['custom_inquiry_type'],
    );
  }
}
