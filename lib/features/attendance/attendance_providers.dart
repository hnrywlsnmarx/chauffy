import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_role.dart';
import '../../data/models/attendance.dart';
import '../../data/models/rest_status.dart';
import '../../data/repositories/attendance_repository.dart';
import '../auth/auth_providers.dart';
import '../auth/session_state.dart';

final todayAttendanceProvider = FutureProvider.autoDispose<Attendance?>((
  ref,
) async {
  final session = ref.watch(sessionStateProvider);
  if (session is! SessionReady || session.role != AppRole.driver) {
    return null;
  }
  return ref.watch(attendanceRepositoryProvider).fetchToday(session.profile.id);
});

final todayRestProvider = FutureProvider.autoDispose<RestStatus?>((ref) async {
  final session = ref.watch(sessionStateProvider);
  if (session is! SessionReady || session.role != AppRole.driver) {
    return null;
  }
  return ref.watch(attendanceRepositoryProvider).fetchRestStatus();
});
