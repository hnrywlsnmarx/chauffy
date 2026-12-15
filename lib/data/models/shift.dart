class Shift {
  const Shift({
    required this.id,
    required this.driverId,
    required this.startAt,
    this.endAt,
    this.flaggedIncompleteAt,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'] as String,
      driverId: json['driver_id'] as String,
      startAt: DateTime.parse(json['start_at'] as String),
      endAt: _parseOptional(json['end_at']),
      flaggedIncompleteAt: _parseOptional(json['flagged_incomplete_at']),
    );
  }

  final String id;
  final String driverId;
  final DateTime startAt;
  final DateTime? endAt;
  final DateTime? flaggedIncompleteAt;

  bool get isOpen => endAt == null && flaggedIncompleteAt == null;
}

DateTime? _parseOptional(Object? value) =>
    value is String ? DateTime.parse(value) : null;
