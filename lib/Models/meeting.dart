class Meeting {
  final String name;
  final String status;
  final String subject;
  final String startTime;
  final String joinUrl;

  Meeting({
    required this.name,
    required this.status,
    required this.subject,
    required this.startTime,
    required this.joinUrl,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      name: json['name'] ?? '',
      status: json['status'] ?? 'Unknown',
      subject: json['subject'] ?? 'No Subject',
      startTime: json['start_time'] ?? '',
      joinUrl: json['join_url'] ?? '',
    );
  }
}
