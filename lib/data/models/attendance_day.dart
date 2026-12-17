import '../../core/utils/date_only.dart';

enum AttendanceDayState {
  open,
  closed,
  incomplete;

  static AttendanceDayState parse(String? value) => switch (value) {
    'closed' => AttendanceDayState.closed,
    'incomplete' => AttendanceDayState.incomplete,
    _ => AttendanceDayState.open,
  };
}

enum HolidayKind {
  national,
  collective;

  static HolidayKind? tryParse(String? value) => switch (value) {
    'national' => HolidayKind.national,
    'collective' => HolidayKind.collective,
    _ => null,
  };
}

int? _seconds(Object? value) => (value as num?)?.toInt();

class AttendanceDay {
  const AttendanceDay({
    required this.attendanceId,
    required this.workDate,
    required this.clockInAt,
    required this.state,
    this.clockOutAt,
    this.countStartAt,
    this.isWeekend = false,
    this.holidayName,
    this.holidayKind,
    this.isOffline = false,
    this.attendanceSeconds,
    this.lunchSeconds = 0,
    this.workedSeconds,
    this.standardSeconds = 0,
    this.normalSeconds,
    this.overtimeSeconds,
  });

  factory AttendanceDay.fromJson(Map<String, dynamic> json) {
    final clockOut = json['clock_out_at'];
    final countStart = json['count_start_at'];
    return AttendanceDay(
      attendanceId: json['attendance_id'] as String,
      workDate: parseDateOnly(json['work_date'] as String),
      clockInAt: DateTime.parse(json['clock_in_at'] as String),
      clockOutAt: clockOut is String ? DateTime.parse(clockOut) : null,
      countStartAt: countStart is String ? DateTime.parse(countStart) : null,
      state: AttendanceDayState.parse(json['state'] as String?),
      isWeekend: json['is_weekend'] as bool? ?? false,
      holidayName: (json['holiday_name'] as String?)?.trim(),
      holidayKind: HolidayKind.tryParse(json['holiday_kind'] as String?),
      isOffline: json['is_offline'] as bool? ?? false,
      attendanceSeconds: _seconds(json['attendance_seconds']),
      lunchSeconds: _seconds(json['lunch_seconds']) ?? 0,
      workedSeconds: _seconds(json['worked_seconds']),
      standardSeconds: _seconds(json['standard_seconds']) ?? 0,
      normalSeconds: _seconds(json['normal_seconds']),
      overtimeSeconds: _seconds(json['overtime_seconds']),
    );
  }

  final String attendanceId;
  final DateTime workDate;
  final DateTime clockInAt;
  final DateTime? clockOutAt;
  final DateTime? countStartAt;
  final AttendanceDayState state;
  final bool isWeekend;
  final String? holidayName;
  final HolidayKind? holidayKind;
  final bool isOffline;
  final int? attendanceSeconds;
  final int lunchSeconds;
  final int? workedSeconds;
  final int standardSeconds;
  final int? normalSeconds;
  final int? overtimeSeconds;

  bool get hasOvertime => (overtimeSeconds ?? 0) > 0;

  int elapsedSeconds(DateTime now) {
    final recorded = attendanceSeconds;
    if (recorded != null) {
      return recorded;
    }
    final start = countStartAt;
    if (state != AttendanceDayState.open || start == null) {
      return 0;
    }
    final elapsed = now.difference(start).inSeconds;
    return elapsed < 0 ? 0 : elapsed;
  }

  int runningWorkedSeconds(DateTime now) {
    final worked = workedSeconds;
    if (worked != null) {
      return worked;
    }
    final elapsed = elapsedSeconds(now);
    return elapsed - (elapsed < lunchSeconds ? elapsed : lunchSeconds);
  }
}
