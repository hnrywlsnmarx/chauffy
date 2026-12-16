class Attendance {
  const Attendance({
    required this.id,
    required this.clockInAt,
    this.clockOutAt,
    this.isToday = true,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    final clockOut = json['clock_out_at'];
    return Attendance(
      id: json['id'] as String,
      clockInAt: DateTime.parse(json['clock_in_at'] as String),
      clockOutAt: clockOut is String ? DateTime.parse(clockOut) : null,
      isToday: json['is_today'] as bool? ?? true,
    );
  }

  final String id;
  final DateTime clockInAt;
  final DateTime? clockOutAt;
  final bool isToday;

  bool get isClockedOut => clockOutAt != null;
}
