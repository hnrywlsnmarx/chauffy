import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_only.dart';
import '../../data/models/app_role.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/calendar_repository.dart';
import '../../data/repositories/leave_repository.dart';
import '../auth/auth_providers.dart';
import '../auth/session_state.dart';
import 'attendance_summary_logic.dart';

const _restingLookbackDays = 365;

final attendanceSummaryProvider = FutureProvider.autoDispose
    .family<SummaryData?, DateTime>((ref, month) async {
      final session = ref.watch(sessionStateProvider);
      if (session is! SessionReady || session.role != AppRole.driver) {
        return null;
      }
      final now = DateTime.now();
      final today = appToday(now);
      final from = monthStart(month);
      final to = monthEnd(month);
      final driverId = session.profile.id;
      final attendance = ref.watch(attendanceRepositoryProvider);
      final (days, leaves, calendar, firstWorkDate, restDates) = await (
        attendance.fetchSummary(from, to),
        ref
            .watch(leaveRepositoryProvider)
            .fetchActiveBetween(driverId, from, to),
        ref.watch(calendarRepositoryProvider).fetchCalendar(from, to),
        attendance.fetchFirstWorkDate(
          driverId,
          addDays(today, -_restingLookbackDays),
        ),
        attendance.fetchRestDates(driverId, from, to),
      ).wait;
      return buildSummary(
        days: days,
        leaves: leaves,
        calendar: calendar,
        month: month,
        today: today,
        now: now,
        firstWorkDate: firstWorkDate,
        restDates: restDates,
      );
    });
