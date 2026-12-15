enum LocationStatus {
  ok('ok'),
  denied('denied'),
  unavailable('unavailable');

  const LocationStatus(this.value);

  final String value;
}

class LocationFix {
  const LocationFix.ok({
    required double this.lat,
    required double this.lng,
    this.accuracyMeters,
  }) : status = LocationStatus.ok;

  const LocationFix.denied()
    : status = LocationStatus.denied,
      lat = null,
      lng = null,
      accuracyMeters = null;

  const LocationFix.unavailable()
    : status = LocationStatus.unavailable,
      lat = null,
      lng = null,
      accuracyMeters = null;

  final LocationStatus status;
  final double? lat;
  final double? lng;
  final double? accuracyMeters;

  bool get hasCoordinates => status == LocationStatus.ok;

  Map<String, Object?> toRpcParams() => {
    'p_location_status': status.value,
    'p_lat': lat,
    'p_lng': lng,
    'p_accuracy_m': accuracyMeters,
  };
}
