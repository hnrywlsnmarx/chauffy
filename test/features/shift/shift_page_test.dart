import 'dart:io';

import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/location_fix.dart';
import 'package:chauffy/data/models/pickup_arrival.dart';
import 'package:chauffy/data/models/shift.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/localized_app.dart';

final _openShift = Shift(
  id: 'shift-open',
  driverId: 'user-1',
  startAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 25)),
);

final _openArrival = PickupArrival(
  id: 'arrival-open',
  driverId: 'user-1',
  arrivedAt: DateTime.now().subtract(const Duration(minutes: 12)),
);

Future<AppHarness> _pumpDriver(
  WidgetTester tester, {
  FakeShiftRepository? shifts,
  FakePickupRepository? pickups,
  FakeLocationService? location,
}) async {
  final harness = AppHarness(
    shifts: shifts,
    pickups: pickups,
    location: location,
  );
  await harness.pump(tester, readySession(AppRole.driver));
  await openTripLog(tester);
  return harness;
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('start trip records a trip with location and shows open trip', (
    tester,
  ) async {
    final harness = await _pumpDriver(tester);

    expect(find.text(en.tripReadyTitle), findsOneWidget);
    await _tapKey(tester, 'start-trip');

    expect(harness.shifts.starts, hasLength(1));
    final call = harness.shifts.starts.single;
    expect(call.location.status, LocationStatus.ok);
    expect(call.location.lat, -6.2);
    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(call.shiftId),
      isTrue,
    );
    expect(find.byKey(const ValueKey('trip-open')), findsOneWidget);
    expect(find.text(en.dropOffButton), findsOneWidget);
    expect(find.textContaining('Trip started at'), findsOneWidget);
    expect(find.textContaining(en.recordedWithoutLocation), findsNothing);
  });

  testWidgets('start trip without location permission is still recorded', (
    tester,
  ) async {
    final harness = await _pumpDriver(
      tester,
      location: FakeLocationService(const LocationFix.denied()),
    );

    await _tapKey(tester, 'start-trip');

    expect(harness.shifts.starts.single.location.status, LocationStatus.denied);
    expect(harness.shifts.starts.single.location.lat, isNull);
    expect(find.textContaining(en.recordedWithoutLocation), findsOneWidget);
  });

  testWidgets('open trip shows start time and elapsed time', (tester) async {
    await _pumpDriver(
      tester,
      shifts: FakeShiftRepository(openShift: _openShift),
    );

    expect(find.text(en.tripOpenTitle), findsOneWidget);
    expect(find.text(en.tripElapsed(1, 25)), findsOneWidget);
    expect(find.byKey(const ValueKey('start-trip')), findsNothing);
    expect(find.byKey(const ValueKey('arrive')), findsNothing);
  });

  testWidgets('drop off asks for confirmation before ending the trip', (
    tester,
  ) async {
    final harness = await _pumpDriver(
      tester,
      shifts: FakeShiftRepository(openShift: _openShift),
    );

    await _tapKey(tester, 'drop-off');
    expect(find.text(en.dropOffConfirmTitle), findsOneWidget);
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
    expect(harness.shifts.ends, isEmpty);

    await _tapKey(tester, 'drop-off');
    await _tapKey(tester, 'confirm-drop-off');

    expect(harness.shifts.ends.single.shiftId, 'shift-open');
    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);
    expect(find.textContaining('Drop off recorded at'), findsOneWidget);
  });

  testWidgets('retry after a network error reuses the same trip id', (
    tester,
  ) async {
    final shifts = FakeShiftRepository()
      ..nextError = const SocketException('offline');
    final harness = await _pumpDriver(tester, shifts: shifts);

    await _tapKey(tester, 'start-trip');
    expect(find.text(en.actionErrorNetwork), findsOneWidget);
    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);

    await _tapKey(tester, 'start-trip');
    expect(harness.shifts.starts, hasLength(2));
    expect(harness.shifts.starts[0].shiftId, harness.shifts.starts[1].shiftId);
    expect(find.byKey(const ValueKey('trip-open')), findsOneWidget);
  });

  testWidgets('server rejection is shown in the active language', (
    tester,
  ) async {
    final shifts = FakeShiftRepository()
      ..nextError = const PostgrestException(message: 'open_shift_exists');
    await _pumpDriver(tester, shifts: shifts);

    await tester.tap(find.byKey(const ValueKey('profile-menu')));
    await tester.pumpAndSettle();
    await _tapKey(tester, 'language-id');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await _tapKey(tester, 'start-trip');
    expect(find.text(id.actionErrorOpenTripExists), findsOneWidget);
  });

  testWidgets('driver sees pending pickup requests with note', (tester) async {
    await _pumpDriver(
      tester,
      pickups: FakePickupRepository([pendingRequest(note: 'Lobby kantor')]),
    );

    expect(find.byKey(const ValueKey('pending-requests')), findsOneWidget);
    expect(find.text(en.pickupRequestedTitle), findsOneWidget);
    expect(find.text('Lobby kantor'), findsOneWidget);
  });

  testWidgets('no banner when there are no pending requests', (tester) async {
    await _pumpDriver(tester);
    expect(find.byKey(const ValueKey('pending-requests')), findsNothing);
  });

  testWidgets('arrive records arrival with location and waits for start', (
    tester,
  ) async {
    final harness = await _pumpDriver(tester);

    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);
    expect(find.text(en.arriveButton), findsOneWidget);
    await _tapKey(tester, 'arrive');

    final call = harness.shifts.arrivals.single;
    expect(call.location.status, LocationStatus.ok);
    expect(harness.shifts.starts, isEmpty);
    expect(find.byKey(const ValueKey('trip-arrived')), findsOneWidget);
    expect(find.textContaining('Arrival recorded at'), findsOneWidget);
    expect(find.byKey(const ValueKey('arrive')), findsNothing);
    expect(find.byKey(const ValueKey('start-trip')), findsOneWidget);
  });

  testWidgets('arrived card shows waiting time and starts the trip', (
    tester,
  ) async {
    final harness = await _pumpDriver(
      tester,
      shifts: FakeShiftRepository(openArrival: _openArrival),
    );

    expect(find.text(en.arrivedTitle), findsOneWidget);
    expect(find.text(en.tripElapsed(0, 12)), findsOneWidget);
    await _tapKey(tester, 'start-trip');

    expect(harness.shifts.starts, hasLength(1));
    expect(find.byKey(const ValueKey('trip-open')), findsOneWidget);
  });

  testWidgets('driver can cancel an arrival after confirming', (tester) async {
    final harness = await _pumpDriver(
      tester,
      shifts: FakeShiftRepository(openArrival: _openArrival),
    );

    await _tapKey(tester, 'cancel-arrival');
    expect(find.text(en.cancelArrivalConfirm), findsOneWidget);
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
    expect(harness.shifts.cancelledArrivals, isEmpty);

    await _tapKey(tester, 'cancel-arrival');
    await _tapKey(tester, 'confirm-cancel-arrival');

    expect(harness.shifts.cancelledArrivals, ['arrival-open']);
    expect(find.text(en.arrivalCancelled), findsOneWidget);
    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);
  });

  testWidgets('retry after a network error reuses the same arrival id', (
    tester,
  ) async {
    final shifts = FakeShiftRepository()
      ..nextError = const SocketException('offline');
    final harness = await _pumpDriver(tester, shifts: shifts);

    await _tapKey(tester, 'arrive');
    expect(find.text(en.actionErrorNetwork), findsOneWidget);
    await _tapKey(tester, 'arrive');

    final calls = harness.shifts.arrivals;
    expect(calls, hasLength(2));
    expect(calls[0].arrivalId, calls[1].arrivalId);
    expect(find.byKey(const ValueKey('trip-arrived')), findsOneWidget);
  });

  testWidgets('closed arrival error reloads the trip state', (tester) async {
    final shifts = FakeShiftRepository(openArrival: _openArrival);
    await _pumpDriver(tester, shifts: shifts);
    shifts
      ..nextError = const PostgrestException(message: 'arrival_not_found')
      ..openArrival = null;

    await _tapKey(tester, 'cancel-arrival');
    await _tapKey(tester, 'confirm-cancel-arrival');

    expect(find.text(en.actionErrorArrivalClosed), findsOneWidget);
    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);
  });

  testWidgets('driver banner hides requests the driver already arrived for', (
    tester,
  ) async {
    await _pumpDriver(
      tester,
      pickups: FakePickupRepository([arrivedRequest()]),
    );
    expect(find.byKey(const ValueKey('pending-requests')), findsNothing);
  });
}
