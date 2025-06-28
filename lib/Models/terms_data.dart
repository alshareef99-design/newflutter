class TermsData {
  final String title;
  final String termText;

  TermsData({required this.title, required this.termText});

  factory TermsData.fromJson(Map<String, dynamic> json) {
    return TermsData(
      title: json['title'] ?? '',
      termText: json['term_text'] ?? '',
    );
  }
}
