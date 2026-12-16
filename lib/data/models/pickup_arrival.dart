class PickupArrival {
  const PickupArrival({
    required this.id,
    required this.driverId,
    required this.arrivedAt,
    this.shiftId,
    this.cancelledAt,
  });

  factory PickupArrival.fromJson(Map<String, dynamic> json) {
    return PickupArrival(
      id: json['id'] as String,
      driverId: json['driver_id'] as String,
      arrivedAt: DateTime.parse(json['arrived_at'] as String),
      shiftId: json['shift_id'] as String?,
      cancelledAt: switch (json['cancelled_at']) {
        final String value => DateTime.parse(value),
        _ => null,
      },
    );
  }

  final String id;
  final String driverId;
  final DateTime arrivedAt;
  final String? shiftId;
  final DateTime? cancelledAt;

  bool get isOpen => shiftId == null && cancelledAt == null;
}
