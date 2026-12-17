import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_role.dart';
import '../../data/models/leave.dart';
import '../../data/models/work_calendar.dart';
import '../../data/repositories/calendar_repository.dart';
import '../../data/repositories/leave_repository.dart';
import '../auth/auth_providers.dart';
import '../auth/session_state.dart';

final leaveTypesProvider = FutureProvider.autoDispose<List<LeaveType>>((ref) {
  return ref.watch(leaveRepositoryProvider).fetchTypes();
});

typedef LeaveRange = ({DateTime from, DateTime to});

final leaveCalendarProvider = FutureProvider.autoDispose
    .family<WorkCalendar, LeaveRange>((ref, range) {
      return ref
          .watch(calendarRepositoryProvider)
          .fetchCalendar(range.from, range.to);
    });

LeaveRange leaveRangeOf(List<LeaveRequest> leaves) {
  var from = leaves.first.startDate;
  var to = leaves.first.endDate;
  for (final leave in leaves) {
    if (leave.startDate.isBefore(from)) {
      from = leave.startDate;
    }
    if (leave.endDate.isAfter(to)) {
      to = leave.endDate;
    }
  }
  return (from: from, to: to);
}

final myLeaveProvider = FutureProvider.autoDispose<List<LeaveRequest>>((
  ref,
) async {
  final session = ref.watch(sessionStateProvider);
  if (session is! SessionReady || session.role != AppRole.driver) {
    return const [];
  }
  return ref.watch(leaveRepositoryProvider).fetchMine(session.profile.id);
});
