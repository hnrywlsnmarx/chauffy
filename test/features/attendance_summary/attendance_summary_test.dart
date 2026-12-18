import 'package:chauffy/core/preferences/ui_preferences.dart';
import 'package:chauffy/core/utils/date_only.dart';
import 'package:chauffy/data/models/app_role.dart';
import 'package:chauffy/data/models/attendance_day.dart';
import 'package:chauffy/data/models/leave.dart';
import 'package:chauffy/data/models/work_calendar.dart';
import 'package:chauffy/features/attendance_summary/attendance_summary_logic.dart';
import 'package:chauffy/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

final en = AppLocalizationsEn();

const _hour = 3600;

AttendanceDay _day(
  int day, {
  int worked = 8 * _hour,
  int? normal,
  int overtime = 0,
  bool weekend = false,
  HolidayKind? holiday,
  AttendanceDayState state = AttendanceDayState.closed,
}) {
  final date = DateTime.utc(2026, 12, day);
  final closed = state == AttendanceDayState.closed;
  return AttendanceDay(
    attendanceId: 'a-$day',
    workDate: date,
    clockInAt: date,
    clockOutAt: closed ? date.add(const Duration(hours: 10)) : null,
    state: state,
    isWeekend: weekend,
    holidayKind: holiday,
    lunchSeconds: _hour,
    standardSeconds: 8 * _hour,
    workedSeconds: closed ? worked : null,
    normalSeconds: closed ? (normal ?? worked - overtime) : null,
    overtimeSeconds: closed ? overtime : null,
  );
}

LeaveRequest _leave(
  String id,
  DateTime start,
  DateTime end, {
  LeaveStatus status = LeaveStatus.active,
}) {
  return LeaveRequest(
    id: id,
    driverId: 'user-1',
    typeCode: 'annual',
    typeNames: const {
      'en': 'Annual leave',
      'id': 'Cuti tahunan',
      'it': 'Ferie',
    },
    startDate: start,
    endDate: end,
    reason: 'Family',
    status: status,
    createdAt: DateTime.utc(2026, 12, 1),
  );
}

WorkCalendar _december() => WorkCalendar(
  holidays: {
    DateTime.utc(2026, 12, 24): HolidayKind.collective,
    DateTime.utc(2026, 12, 25): HolidayKind.national,
  },
  activations: [
    PolicyActivation(activeFrom: DateTime.utc(2026), weekendDays: const [6, 7]),
  ],
);

SummaryData _decemberSummary({
  DateTime? today,
  Set<DateTime> restDates = const {},
}) => buildSummary(
  days: [
    _day(1, worked: 9 * _hour, overtime: _hour),
    _day(5, worked: 5 * _hour, normal: 0, overtime: 5 * _hour, weekend: true),
    _day(6, worked: 3 * _hour, normal: 0, overtime: 3 * _hour, weekend: true),
    _day(8),
    _day(24, worked: 4 * _hour, holiday: HolidayKind.collective),
    _day(
      25,
      worked: 2 * _hour,
      normal: 0,
      overtime: 2 * _hour,
      holiday: HolidayKind.national,
    ),
  ],
  leaves: [
    _leave('l1', DateTime.utc(2026, 12, 7), DateTime.utc(2026, 12, 9)),
    _leave('l2', DateTime.utc(2026, 12, 12), DateTime.utc(2026, 12, 13)),
    _leave(
      'l3',
      DateTime.utc(2026, 12, 15),
      DateTime.utc(2026, 12, 16),
      status: LeaveStatus.cancelled,
    ),
  ],
  calendar: _december(),
  month: DateTime.utc(2026, 12),
  today: today ?? DateTime.utc(2026, 12, 31),
  now: DateTime.utc(2026, 12, 31, 12),
  firstWorkDate: DateTime.utc(2026, 12),
  restDates: restDates,
);

void main() {
  group('date helpers', () {
    test('app today uses Jakarta time', () {
      expect(
        appToday(DateTime.utc(2026, 12, 16, 17, 30)),
        DateTime.utc(2026, 12, 17),
      );
      expect(
        appToday(DateTime.utc(2026, 12, 16, 16, 59)),
        DateTime.utc(2026, 12, 16),
      );
    });

    test('month bounds and iso dates', () {
      expect(monthStart(DateTime.utc(2026, 2, 14)), DateTime.utc(2026, 2));
      expect(monthEnd(DateTime.utc(2028, 2, 3)), DateTime.utc(2028, 2, 29));
      expect(addMonths(DateTime.utc(2026, 12), 1), DateTime.utc(2027));
      expect(formatIsoDate(DateTime.utc(2026, 1, 5)), '2026-01-05');
      expect(parseDateOnly('2026-12-31'), DateTime.utc(2026, 12, 31));
    });

    test('durations use hours and minutes like the garage', () {
      expect(formatHoursMinutes(28 * _hour + 8 * 60), '28:08');
      expect(formatHoursMinutes(29), '0:00');
      expect(formatHoursMinutes(31), '0:01');
      expect(formatHoursMinutes(-5), '0:00');
    });
  });

  group('work calendar', () {
    test('national holidays are off, collective leave days are working', () {
      final calendar = _december();
      expect(calendar.isWorkingDay(DateTime.utc(2026, 12, 23)), isTrue);
      expect(calendar.isWorkingDay(DateTime.utc(2026, 12, 24)), isTrue);
      expect(calendar.isWorkingDay(DateTime.utc(2026, 12, 25)), isFalse);
      expect(calendar.isWorkingDay(DateTime.utc(2026, 12, 26)), isFalse);
      expect(calendar.isWorkingDay(DateTime.utc(2026, 12, 27)), isFalse);
    });

    test('weekend days follow the policy active on that date', () {
      final calendar = WorkCalendar(
        activations: [
          PolicyActivation(
            activeFrom: DateTime.utc(2026, 12, 15),
            weekendDays: const [7],
          ),
          PolicyActivation(
            activeFrom: DateTime.utc(2026),
            weekendDays: const [6, 7],
          ),
        ],
      );
      expect(calendar.isWorkingDay(DateTime.utc(2026, 12, 12)), isFalse);
      expect(calendar.isWorkingDay(DateTime.utc(2026, 12, 19)), isTrue);
      expect(WorkCalendar().weekendDaysOn(DateTime.utc(2026)), [6, 7]);
    });
  });

  group('summary breakdown', () {
    test('days are bucketed like the garage dashboard', () {
      expect(dayBucket(_day(1)), DayBucket.regular);
      expect(dayBucket(_day(5, weekend: true)), DayBucket.saturday);
      expect(dayBucket(_day(6, weekend: true)), DayBucket.sundayHoliday);
      expect(
        dayBucket(_day(24, holiday: HolidayKind.collective)),
        DayBucket.regular,
      );
      expect(
        dayBucket(_day(25, holiday: HolidayKind.national)),
        DayBucket.sundayHoliday,
      );
    });

    test('attendance, hours and overtime per bucket', () {
      final breakdown = _decemberSummary().breakdown;

      expect(breakdown.bucket(DayBucket.regular).days, 3);
      expect(breakdown.bucket(DayBucket.saturday).days, 1);
      expect(breakdown.bucket(DayBucket.sundayHoliday).days, 2);

      expect(breakdown.hoursSeconds(DayBucket.regular), 20 * _hour);
      expect(breakdown.hoursSeconds(DayBucket.saturday), 0);
      expect(breakdown.hoursSeconds(DayBucket.sundayHoliday), 0);

      expect(breakdown.bucket(DayBucket.regular).overtimeSeconds, _hour);
      expect(breakdown.bucket(DayBucket.saturday).overtimeSeconds, 5 * _hour);
      expect(
        breakdown.bucket(DayBucket.sundayHoliday).overtimeSeconds,
        5 * _hour,
      );

      expect(breakdown.workedSeconds, 31 * _hour);
      expect(breakdown.overtimeSeconds, 11 * _hour);
    });

    test('leave counts working days without attendance', () {
      final breakdown = _decemberSummary().breakdown;
      expect(breakdown.leaveDays, 2);
    });

    test('resting counts working days without attendance or leave', () {
      expect(_decemberSummary().breakdown.restingDays, 16);
      expect(
        _decemberSummary(
          today: DateTime.utc(2026, 12, 10),
        ).breakdown.restingDays,
        3,
      );
    });

    test('marked rest days count today without double counting', () {
      expect(
        _decemberSummary(
          today: DateTime.utc(2026, 12, 10),
          restDates: {
            DateTime.utc(2026, 12, 3),
            DateTime.utc(2026, 12, 10),
            DateTime.utc(2026, 12, 11),
          },
        ).breakdown.restingDays,
        4,
      );
    });

    test('marked rest days count before the first attendance', () {
      final summary = buildSummary(
        days: const [],
        leaves: const [],
        calendar: _december(),
        month: DateTime.utc(2026, 12),
        today: DateTime.utc(2026, 12, 31),
        now: DateTime.utc(2026, 12, 31),
        restDates: {DateTime.utc(2026, 12, 2)},
      );
      expect(summary.breakdown.restingDays, 1);
    });

    test('resting is zero without attendance in the last year', () {
      final summary = buildSummary(
        days: const [],
        leaves: const [],
        calendar: _december(),
        month: DateTime.utc(2026, 12),
        today: DateTime.utc(2026, 12, 31),
        now: DateTime.utc(2026, 12, 31),
      );
      expect(summary.breakdown.restingDays, 0);
      expect(summary.entries, isEmpty);
    });

    test('an open day counts running work time minus lunch', () {
      final now = DateTime.utc(2026, 12, 17, 6);
      final open = AttendanceDay(
        attendanceId: 'open',
        workDate: DateTime.utc(2026, 12, 17),
        clockInAt: DateTime.utc(2026, 12, 17, 2),
        countStartAt: DateTime.utc(2026, 12, 17, 2),
        state: AttendanceDayState.open,
        lunchSeconds: _hour,
        standardSeconds: 8 * _hour,
      );
      expect(open.runningWorkedSeconds(now), 3 * _hour);
      final summary = buildSummary(
        days: [open],
        leaves: const [],
        calendar: _december(),
        month: DateTime.utc(2026, 12),
        today: DateTime.utc(2026, 12, 17),
        now: now,
        firstWorkDate: DateTime.utc(2026, 12, 17),
      );
      expect(summary.breakdown.workedSeconds, 3 * _hour);
      expect(summary.breakdown.hoursSeconds(DayBucket.regular), 3 * _hour);
    });

    test('entries list attendance and leave-only working days', () {
      final summary = _decemberSummary();
      expect(summary.entries.map((e) => e.date.day), [
        25,
        24,
        9,
        8,
        7,
        6,
        5,
        1,
      ]);
      expect(
        summary.entries.firstWhere((e) => e.date.day == 7).leave?.id,
        'l1',
      );

      List<int> days(SummaryFilter filter) => filterSummaryEntries(
        summary.entries,
        filter,
      ).map((e) => e.date.day).toList();
      expect(days(SummaryFilter.complete), [25, 24, 8, 6, 5, 1]);
      expect(days(SummaryFilter.incomplete), isEmpty);
      expect(SummaryFilter.values, hasLength(3));
    });
  });

  group('summary tab', () {
    testWidgets('shows the breakdown groups and three filters', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final first = monthStart(appToday());
      final harness = AppHarness(
        attendance: FakeAttendanceRepository(
          days: [
            AttendanceDay(
              attendanceId: 'a1',
              workDate: first,
              clockInAt: first,
              clockOutAt: first.add(const Duration(hours: 10)),
              state: AttendanceDayState.closed,
              workedSeconds: 9 * _hour,
              normalSeconds: 8 * _hour,
              overtimeSeconds: _hour,
              standardSeconds: 8 * _hour,
            ),
          ],
        ),
      );
      await harness.pump(tester, readySession(AppRole.driver));
      await tester.tap(find.byKey(const ValueKey('nav-summary')));
      await tester.pumpAndSettle();

      expect(find.text(en.attendanceSummaryTitle), findsOneWidget);
      expect(
        find.byKey(const ValueKey('summary-group-attendance')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('summary-breakdown-toggle')));
      await tester.pumpAndSettle();
      expect(harness.uiPreferences.readBool(summaryBreakdownOpenKey), isTrue);
      for (final group in [
        'attendance',
        'hours',
        'overtime',
        'overall',
        'leave',
      ]) {
        expect(find.byKey(ValueKey('summary-group-$group')), findsOneWidget);
      }
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('overall-worked')),
          matching: find.text('9:00'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('summary-filter-all')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('summary-filter-overtime')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('summary-filter-leave')), findsNothing);
      expect(
        find.byKey(ValueKey('summary-entry-${formatIsoDate(first)}')),
        findsOneWidget,
      );

      final next = tester.widget<IconButton>(
        find.byKey(const ValueKey('summary-next-month')),
      );
      expect(next.onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('summary-filter-incomplete')));
      await tester.pumpAndSettle();
      expect(find.text(en.summaryEmptyFiltered), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('summary-prev-month')));
      await tester.pumpAndSettle();
      expect(find.text(en.summaryEmpty), findsOneWidget);
      expect(harness.attendance.summaryRanges.last.$1, addMonths(first, -1));
    });

    testWidgets('summary and leave tabs follow their toggles', (tester) async {
      await AppHarness(
        settings: FakeSettingsRepository({
          'attendance_summary': false,
          'leave': false,
        }),
      ).pump(tester, readySession(AppRole.driver));

      expect(find.byKey(const ValueKey('nav-summary')), findsNothing);
      expect(find.byKey(const ValueKey('nav-leave')), findsNothing);
      expect(find.byKey(const ValueKey('nav-attendance')), findsOneWidget);
    });
  });
}
