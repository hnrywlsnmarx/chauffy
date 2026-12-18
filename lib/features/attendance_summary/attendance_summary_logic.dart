import '../../core/utils/date_only.dart';
import '../../data/models/attendance_day.dart';
import '../../data/models/leave.dart';
import '../../data/models/work_calendar.dart';

enum SummaryFilter { all, complete, incomplete }

enum DayBucket { regular, saturday, sundayHoliday }

DayBucket dayBucket(AttendanceDay day) {
  if (day.holidayKind == HolidayKind.national) {
    return DayBucket.sundayHoliday;
  }
  if (day.holidayKind == HolidayKind.collective || !day.isWeekend) {
    return DayBucket.regular;
  }
  return day.workDate.weekday == DateTime.saturday
      ? DayBucket.saturday
      : DayBucket.sundayHoliday;
}

class SummaryEntry {
  const SummaryEntry({required this.date, this.attendance, this.leave});

  final DateTime date;
  final AttendanceDay? attendance;
  final LeaveRequest? leave;

  bool matches(SummaryFilter filter) => switch (filter) {
    SummaryFilter.all => true,
    SummaryFilter.complete => attendance?.state == AttendanceDayState.closed,
    SummaryFilter.incomplete =>
      attendance != null && attendance!.state != AttendanceDayState.closed,
  };
}

class BucketTotal {
  const BucketTotal({
    this.days = 0,
    this.workedSeconds = 0,
    this.normalSeconds = 0,
    this.overtimeSeconds = 0,
  });

  final int days;
  final int workedSeconds;
  final int normalSeconds;
  final int overtimeSeconds;

  BucketTotal add(AttendanceDay day, DateTime now) {
    final worked = day.runningWorkedSeconds(now);
    return BucketTotal(
      days: days + 1,
      workedSeconds: workedSeconds + worked,
      normalSeconds:
          normalSeconds +
          (day.normalSeconds ??
              (worked < day.standardSeconds ? worked : day.standardSeconds)),
      overtimeSeconds: overtimeSeconds + (day.overtimeSeconds ?? 0),
    );
  }
}

class SummaryBreakdown {
  const SummaryBreakdown({
    required this.buckets,
    required this.workedSeconds,
    required this.overtimeSeconds,
    required this.leaveDays,
    required this.restingDays,
  });

  final Map<DayBucket, BucketTotal> buckets;
  final int workedSeconds;
  final int overtimeSeconds;
  final int leaveDays;
  final int restingDays;

  BucketTotal bucket(DayBucket bucket) =>
      buckets[bucket] ?? const BucketTotal();

  int hoursSeconds(DayBucket value) =>
      value == DayBucket.regular ? bucket(value).normalSeconds : 0;
}

class SummaryData {
  const SummaryData({required this.entries, required this.breakdown});

  final List<SummaryEntry> entries;
  final SummaryBreakdown breakdown;
}

bool _inRange(DateTime date, DateTime from, DateTime to) =>
    !date.isBefore(from) && !date.isAfter(to);

Map<DateTime, LeaveRequest> leaveDaysByDate({
  required List<LeaveRequest> leaves,
  required DateTime from,
  required DateTime to,
  required WorkCalendar calendar,
  required Set<DateTime> attended,
}) {
  final byDate = <DateTime, LeaveRequest>{};
  for (final leave in leaves.where((leave) => leave.isActive)) {
    var date = leave.startDate.isBefore(from) ? from : leave.startDate;
    final last = leave.endDate.isAfter(to) ? to : leave.endDate;
    while (!date.isAfter(last)) {
      if (calendar.isWorkingDay(date) && !attended.contains(date)) {
        byDate.putIfAbsent(date, () => leave);
      }
      date = addDays(date, 1);
    }
  }
  return byDate;
}

int restingDays({
  required DateTime? firstWorkDate,
  required DateTime from,
  required DateTime to,
  required WorkCalendar calendar,
  required Set<DateTime> attended,
  required Set<DateTime> onLeave,
  Set<DateTime> rested = const {},
  DateTime? restedTo,
}) {
  final resting = <DateTime>{
    for (final date in rested)
      if (_inRange(date, from, restedTo ?? to) &&
          !attended.contains(date) &&
          !onLeave.contains(date))
        date,
  };
  if (firstWorkDate != null) {
    var date = firstWorkDate.isAfter(from) ? firstWorkDate : from;
    while (!date.isAfter(to)) {
      if (calendar.isWorkingDay(date) &&
          !attended.contains(date) &&
          !onLeave.contains(date)) {
        resting.add(date);
      }
      date = addDays(date, 1);
    }
  }
  return resting.length;
}

SummaryData buildSummary({
  required List<AttendanceDay> days,
  required List<LeaveRequest> leaves,
  required WorkCalendar calendar,
  required DateTime month,
  required DateTime today,
  required DateTime now,
  DateTime? firstWorkDate,
  Set<DateTime> restDates = const {},
}) {
  final from = monthStart(month);
  final to = monthEnd(month);
  final attendanceByDate = {
    for (final day in days)
      if (_inRange(day.workDate, from, to)) day.workDate: day,
  };
  final attended = attendanceByDate.keys.toSet();
  final leaveByDate = leaveDaysByDate(
    leaves: leaves,
    from: from,
    to: to,
    calendar: calendar,
    attended: attended,
  );
  final onLeaveAnyDay = <DateTime>{
    for (final leave in leaves.where((leave) => leave.isActive))
      for (
        var date = leave.startDate;
        !date.isAfter(leave.endDate);
        date = addDays(date, 1)
      )
        date,
  };

  final buckets = <DayBucket, BucketTotal>{};
  var worked = 0;
  var overtime = 0;
  for (final day in attendanceByDate.values) {
    final bucket = dayBucket(day);
    buckets[bucket] = (buckets[bucket] ?? const BucketTotal()).add(day, now);
    worked += day.runningWorkedSeconds(now);
    overtime += day.overtimeSeconds ?? 0;
  }

  final yesterday = addDays(today, -1);
  final restingTo = to.isAfter(yesterday) ? yesterday : to;

  final dates = {...attendanceByDate.keys, ...leaveByDate.keys}.toList()
    ..sort((a, b) => b.compareTo(a));
  return SummaryData(
    entries: [
      for (final date in dates)
        SummaryEntry(
          date: date,
          attendance: attendanceByDate[date],
          leave: leaveByDate[date],
        ),
    ],
    breakdown: SummaryBreakdown(
      buckets: buckets,
      workedSeconds: worked,
      overtimeSeconds: overtime,
      leaveDays: leaveByDate.length,
      restingDays: restingDays(
        firstWorkDate: firstWorkDate,
        from: from,
        to: restingTo,
        calendar: calendar,
        attended: attended,
        onLeave: onLeaveAnyDay,
        rested: restDates,
        restedTo: today.isAfter(to) ? to : today,
      ),
    ),
  );
}

List<SummaryEntry> filterSummaryEntries(
  List<SummaryEntry> entries,
  SummaryFilter filter,
) => [
  for (final entry in entries)
    if (entry.matches(filter)) entry,
];

String formatHoursMinutes(int seconds) {
  final totalMinutes = seconds <= 0 ? 0 : (seconds / 60).round();
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  return '$hours:${minutes.toString().padLeft(2, '0')}';
}
