import 'package:chauffy/data/models/pickup_arrival.dart';
import 'package:chauffy/data/models/pickup_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('arrived request is open and carries the arrival time', () {
    final request = PickupRequest.fromJson({
      'id': 'r1',
      'requested_by': 'd1',
      'status': 'arrived',
      'created_at': '2026-12-16T01:00:00Z',
      'arrived_at': '2026-12-16T01:20:00Z',
      'note': null,
    });

    expect(request.status, PickupStatus.arrived);
    expect(request.isArrived, isTrue);
    expect(request.isPending, isFalse);
    expect(request.isOpen, isTrue);
    expect(request.arrivedAt, DateTime.utc(2026, 12, 16, 1, 20));
  });

  test('pending request has no arrival time', () {
    final request = PickupRequest.fromJson({
      'id': 'r1',
      'requested_by': 'd1',
      'status': 'pending',
      'created_at': '2026-12-16T01:00:00Z',
    });

    expect(request.isOpen, isTrue);
    expect(request.arrivedAt, isNull);
  });

  test('fulfilled, cancelled and unknown requests are not open', () {
    for (final status in ['fulfilled', 'cancelled', 'something-new']) {
      final request = PickupRequest.fromJson({
        'id': 'r1',
        'requested_by': 'd1',
        'status': status,
        'created_at': '2026-12-16T01:00:00Z',
      });
      expect(request.isOpen, isFalse, reason: status);
    }
  });

  test('arrival is open until linked to a trip or cancelled', () {
    PickupArrival parse(Map<String, Object?> extra) => PickupArrival.fromJson({
      'id': 'a1',
      'driver_id': 'u1',
      'arrived_at': '2026-12-16T01:20:00Z',
      ...extra,
    });

    expect(parse({}).isOpen, isTrue);
    expect(parse({'shift_id': 's1'}).isOpen, isFalse);
    expect(parse({'cancelled_at': '2026-12-16T01:30:00Z'}).isOpen, isFalse);
    expect(parse({}).arrivedAt, DateTime.utc(2026, 12, 16, 1, 20));
  });
}
