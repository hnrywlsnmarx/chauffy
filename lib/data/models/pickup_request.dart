enum PickupStatus {
  pending('pending'),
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
  });

  factory PickupRequest.fromJson(Map<String, dynamic> json) {
    return PickupRequest(
      id: json['id'] as String,
      requestedBy: json['requested_by'] as String,
      status: PickupStatus.parse(json['status'] as String?),
      createdAt: DateTime.parse(json['created_at'] as String),
      note: json['note'] as String?,
    );
  }

  final String id;
  final String requestedBy;
  final PickupStatus status;
  final DateTime createdAt;
  final String? note;

  bool get isPending => status == PickupStatus.pending;
}
