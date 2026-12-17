import 'package:chauffy/core/errors/action_failure.dart';
import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/attendance.dart';
import 'package:chauffy/data/models/shift.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';
import 'support/localized_app.dart';

void main() {
  test('attendance parses the log row', () {
    final attendance = Attendance.fromJson({
      'id': 'a-1',
      'clock_in_at': '2026-12-15T00:30:00Z',
      'clock_out_at': null,
      'is_today': true,
    });
    expect(attendance.isClockedOut, isFalse);
    expect(attendance.clockInAt, DateTime.utc(2026, 12, 15, 0, 30));
  });

  test('attendance and arrival errors are classified', () {
    expect(
      classifyActionError(
        const PostgrestException(message: 'already_clocked_in'),
      ),
      ActionFailure.alreadyClockedIn,
    );
    expect(
      classifyActionError(
        const PostgrestException(message: 'attendance_day_ended'),
      ),
      ActionFailure.attendanceDayEnded,
    );
    expect(
      classifyActionError(
        const PostgrestException(message: 'feature_disabled'),
      ),
      ActionFailure.featureDisabled,
    );
  });

  testWidgets('driver lands on attendance first', (tester) async {
    await AppHarness().pump(tester, readySession(AppRole.driver));

    expect(find.byKey(const ValueKey('attendance-ready')), findsOneWidget);
    expect(find.byKey(const ValueKey('trip-ready')), findsNothing);
  });

  testWidgets('driver clocks in, then clocks out, then is done', (
    tester,
  ) async {
    final harness = AppHarness();
    await harness.pump(tester, readySession(AppRole.driver));

    expect(find.byKey(const ValueKey('attendance-ready')), findsOneWidget);
    expect(find.text(en.clockInButton), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('clock-in')));
    await tester.pumpAndSettle();

    expect(harness.attendance.clockIns, hasLength(1));
    expect(find.byKey(const ValueKey('attendance-open')), findsOneWidget);
    expect(find.text(en.clockOutButton), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('clock-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-clock-out')));
    await tester.pumpAndSettle();

    expect(harness.attendance.clockOuts, harness.attendance.clockIns);
    expect(find.byKey(const ValueKey('attendance-done')), findsOneWidget);
    expect(find.text(en.attendanceDoneTitle), findsOneWidget);
  });

  testWidgets('clock out can be cancelled', (tester) async {
    final harness = AppHarness(
      attendance: FakeAttendanceRepository(
        today: Attendance(id: 'a-1', clockInAt: DateTime.utc(2026, 12, 15)),
      ),
    );
    await harness.pump(tester, readySession(AppRole.driver));

    await tester.tap(find.byKey(const ValueKey('clock-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();

    expect(harness.attendance.clockOuts, isEmpty);
    expect(find.byKey(const ValueKey('attendance-open')), findsOneWidget);
  });

  testWidgets('already clocked in error shows a message and reloads', (
    tester,
  ) async {
    final harness = AppHarness();
    await harness.pump(tester, readySession(AppRole.driver));
    harness.attendance.nextError = const PostgrestException(
      message: 'already_clocked_in',
    );

    await tester.tap(find.byKey(const ValueKey('clock-in')));
    await tester.pumpAndSettle();

    expect(find.text(en.actionErrorAlreadyClockedIn), findsOneWidget);
  });

  testWidgets('arrived button is hidden when turned off', (tester) async {
    final harness = AppHarness(
      settings: FakeSettingsRepository({'arrival': false}),
    );
    await harness.pump(tester, readySession(AppRole.driver));
    await openTripLog(tester);

    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);
    expect(find.byKey(const ValueKey('arrive')), findsNothing);
    expect(find.byKey(const ValueKey('start-trip')), findsOneWidget);
  });

  testWidgets('arrived button is shown when turned on', (tester) async {
    await AppHarness().pump(tester, readySession(AppRole.driver));
    await openTripLog(tester);

    expect(find.byKey(const ValueKey('arrive')), findsOneWidget);
    expect(find.byKey(const ValueKey('start-trip')), findsOneWidget);
  });

  testWidgets('tabs follow the selected language', (tester) async {
    await AppHarness(
      storedLanguage: 'id',
    ).pump(tester, readySession(AppRole.driver));

    expect(find.text(id.navTripLog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('nav-attendance')),
        matching: find.text(id.navAttendance),
      ),
      findsOneWidget,
    );
  });

  testWidgets('attendance tab is hidden when turned off', (tester) async {
    await AppHarness(
      settings: FakeSettingsRepository({'attendance': false}),
    ).pump(tester, readySession(AppRole.driver));

    expect(find.byKey(const ValueKey('nav-attendance')), findsNothing);
    expect(find.byKey(const ValueKey('trip-ready')), findsOneWidget);
  });

  testWidgets('pickup request card is hidden when turned off', (tester) async {
    await AppHarness(
      settings: FakeSettingsRepository({'pickup_request': false}),
    ).pump(tester, readySession(AppRole.director));

    expect(find.byKey(const ValueKey('request-idle')), findsNothing);
  });

  testWidgets('trip log tab is hidden when turned off', (tester) async {
    await AppHarness(
      settings: FakeSettingsRepository({'trip_log': false}),
    ).pump(tester, readySession(AppRole.driver));

    expect(find.byKey(const ValueKey('nav-trip-log')), findsNothing);
    expect(find.byKey(const ValueKey('attendance-ready')), findsOneWidget);
  });

  testWidgets('open trip keeps the trip log tab while turned off', (
    tester,
  ) async {
    await AppHarness(
      settings: FakeSettingsRepository({'trip_log': false}),
      shifts: FakeShiftRepository(
        openShift: Shift(
          id: 's-1',
          driverId: 'user-1',
          startAt: DateTime.utc(2026, 12, 15, 2),
        ),
      ),
    ).pump(tester, readySession(AppRole.driver));

    expect(find.byKey(const ValueKey('nav-trip-log')), findsOneWidget);
  });

  testWidgets('driver sees a notice when every feature is off', (tester) async {
    await AppHarness(
      settings: FakeSettingsRepository({
        'trip_log': false,
        'attendance': false,
        'attendance_summary': false,
        'leave': false,
      }),
    ).pump(tester, readySession(AppRole.driver));

    expect(find.byKey(const ValueKey('no-features')), findsOneWidget);
    expect(find.text(en.noFeaturesTitle), findsOneWidget);
  });
}
