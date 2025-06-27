class PowerOfAttorneyData {
  final Map<String, dynamic> fields;

  PowerOfAttorneyData({required this.fields});

  factory PowerOfAttorneyData.fromJson(Map<String, dynamic> json) {
    return PowerOfAttorneyData(
      fields: json,
    );
  }

  Map<String, dynamic> toJson() {
    return fields;
  }
}
