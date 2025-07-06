import 'dart:convert'; // Added to decode comments JSON string

class TicketComment {
  final String comment;
  final String by;
  final String name;

  TicketComment({required this.comment, required this.by, required this.name});

  factory TicketComment.fromJson(Map<String, dynamic> json) {
    return TicketComment(
      comment: json['comment'] ?? '',
      by: json['by'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class Ticket {
  final String name;
  final String subject;
  final String status;
  final String priority;
  final String description;
  final String? inquiryType;
  final List<TicketComment> comments;

  Ticket(
      {required this.name,
      required this.subject,
      required this.status,
      required this.priority,
      required this.description,
      this.inquiryType,
      this.comments = const []});

  factory Ticket.fromJson(Map<String, dynamic> json) {
    // Parse comments from _comments string if provided
    List<TicketComment> parsedComments = [];
    if (json.containsKey('_comments') &&
        json['_comments'] != null &&
        (json['_comments'] as String).isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(json['_comments']);
        if (decoded is List) {
          parsedComments = decoded
              .map((e) => TicketComment.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {
        // Ignore parsing errors and keep comments empty
      }
    }

    return Ticket(
      name: json['name'] ?? '',
      subject: json['subject'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      description: json['description'] ?? '',
      inquiryType: json['custom_inquiry_type'],
      comments: parsedComments,
    );
  }
}
