enum PickupStatus {
  pending('pending'),
  arrived('arrived'),
  cancelled('cancelled'),
  fulfilled('fulfilled'),
  unknown('');

  const PickupStatus(this.value);

  final String value;

  static PickupStatus parse(String? value) {
    for (final status in PickupStatus.values) {
      if (status.value == value) {
        return status;
      }
    }
    return PickupStatus.unknown;
  }
}

class PickupRequest {
  const PickupRequest({
    required this.id,
    required this.requestedBy,
    required this.status,
    required this.createdAt,
    this.note,
    this.arrivedAt,
  });

  factory PickupRequest.fromJson(Map<String, dynamic> json) {
    return PickupRequest(
      id: json['id'] as String,
      requestedBy: json['requested_by'] as String,
      status: PickupStatus.parse(json['status'] as String?),
      createdAt: DateTime.parse(json['created_at'] as String),
      note: json['note'] as String?,
      arrivedAt: switch (json['arrived_at']) {
        final String value => DateTime.parse(value),
        _ => null,
      },
    );
  }

  final String id;
  final String requestedBy;
  final PickupStatus status;
  final DateTime createdAt;
  final String? note;
  final DateTime? arrivedAt;

  bool get isPending => status == PickupStatus.pending;
  bool get isArrived => status == PickupStatus.arrived;
  bool get isOpen => isPending || isArrived;
}
