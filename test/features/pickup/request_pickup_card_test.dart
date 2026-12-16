import 'package:chauffy/data/models/app_role.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/localized_app.dart';

Future<AppHarness> _pumpDirector(
  WidgetTester tester, {
  FakePickupRepository? pickups,
}) async {
  final harness = AppHarness(
    pickups: (pickups ?? FakePickupRepository())..requesterId = 'user-1',
  );
  await harness.pump(tester, readySession(AppRole.director));
  return harness;
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('director requests a pickup with a note', (tester) async {
    final harness = await _pumpDirector(tester);

    expect(find.text(en.requestPickupTitle), findsOneWidget);
    await _tapKey(tester, 'request-pickup');
    await tester.enterText(
      find.byKey(const ValueKey('request-note')),
      ' Lobby ',
    );
    await _tapKey(tester, 'send-request');

    expect(harness.pickups.requestCalls.single.note, 'Lobby');
    expect(find.text(en.requestSent), findsOneWidget);
    expect(find.byKey(const ValueKey('request-pending')), findsOneWidget);
    expect(find.text('Lobby'), findsOneWidget);
    expect(find.text(en.pickupPendingBody), findsOneWidget);
  });

  testWidgets('empty note is sent as null', (tester) async {
    final harness = await _pumpDirector(tester);

    await _tapKey(tester, 'request-pickup');
    await _tapKey(tester, 'send-request');

    expect(harness.pickups.requestCalls.single.note, isNull);
  });

  testWidgets('dismissing the sheet sends nothing', (tester) async {
    final harness = await _pumpDirector(tester);

    await _tapKey(tester, 'request-pickup');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(harness.pickups.requestCalls, isEmpty);
  });

  testWidgets('director cancels a pending request after confirming', (
    tester,
  ) async {
    final harness = await _pumpDirector(
      tester,
      pickups: FakePickupRepository([pendingRequest(requestedBy: 'user-1')]),
    );

    expect(find.byKey(const ValueKey('request-pending')), findsOneWidget);
    await _tapKey(tester, 'cancel-request');
    await _tapKey(tester, 'confirm-cancel-request');

    expect(harness.pickups.cancelCalls, ['req-1']);
    expect(find.text(en.requestCancelled), findsOneWidget);
    expect(find.byKey(const ValueKey('request-idle')), findsOneWidget);
  });

  testWidgets('request from someone else does not block this director', (
    tester,
  ) async {
    await _pumpDirector(
      tester,
      pickups: FakePickupRepository([pendingRequest(requestedBy: 'other')]),
    );
    expect(find.byKey(const ValueKey('request-idle')), findsOneWidget);
  });

  testWidgets('server error is shown and retry reuses the request id', (
    tester,
  ) async {
    final pickups = FakePickupRepository()
      ..nextError = const PostgrestException(
        message: 'pickup_already_requested',
      );
    final harness = await _pumpDirector(tester, pickups: pickups);

    await _tapKey(tester, 'request-pickup');
    await _tapKey(tester, 'send-request');
    expect(find.text(en.actionErrorAlreadyRequested), findsOneWidget);

    await _tapKey(tester, 'request-pickup');
    await _tapKey(tester, 'send-request');
    final calls = harness.pickups.requestCalls;
    expect(calls, hasLength(2));
    expect(calls[0].requestId, calls[1].requestId);
  });

  testWidgets('director sees when the driver has arrived and can cancel', (
    tester,
  ) async {
    final harness = await _pumpDirector(
      tester,
      pickups: FakePickupRepository([arrivedRequest(requestedBy: 'user-1')]),
    );

    expect(find.byKey(const ValueKey('request-arrived')), findsOneWidget);
    expect(find.text(en.driverArrivedTitle), findsOneWidget);
    expect(find.text(en.driverArrivedBody), findsOneWidget);
    expect(find.byKey(const ValueKey('request-pickup')), findsNothing);

    await _tapKey(tester, 'cancel-request');
    await _tapKey(tester, 'confirm-cancel-request');

    expect(harness.pickups.cancelCalls, ['req-1']);
    expect(find.byKey(const ValueKey('request-idle')), findsOneWidget);
  });
}
