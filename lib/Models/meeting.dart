class Meeting {
  final String name;
  final String subject;
  final String startTime;
  final String? joinUrl;

  Meeting({
    required this.name,
    required this.subject,
    required this.startTime,
    this.joinUrl,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      name: json['name'] ?? '',
      subject: json['meeting_name'] ?? json['subject'] ?? 'No Subject',
      startTime: json['start_date'] ?? json['start_time'] ?? '',
      joinUrl: json['join_url'],
    );
  }
}
