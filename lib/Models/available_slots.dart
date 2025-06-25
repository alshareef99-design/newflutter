class AvailableSlots {
  final String fromTime;
  final String toTime;
  final String name;

  AvailableSlots({
    required this.fromTime,
    required this.toTime,
    required this.name,
  });

  factory AvailableSlots.fromJson(Map<String, dynamic> json) {
    return AvailableSlots(
      fromTime: json['from_time'] ,
      toTime: json['to_time'] ,
      name: json['name'] ,
    );
  }
}
