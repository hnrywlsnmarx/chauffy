class RestStatus {
  const RestStatus({
    this.restId,
    this.restedAt,
    required this.isWorkingDay,
    required this.onLeave,
  });

  factory RestStatus.fromJson(Map<String, dynamic> json) {
    final restedAt = json['rested_at'];
    return RestStatus(
      restId: json['rest_id'] as String?,
      restedAt: restedAt is String ? DateTime.parse(restedAt) : null,
      isWorkingDay: json['is_working_day'] as bool? ?? false,
      onLeave: json['on_leave'] as bool? ?? false,
    );
  }

  final String? restId;
  final DateTime? restedAt;
  final bool isWorkingDay;
  final bool onLeave;

  bool get isResting => restId != null;
}
