import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_role.dart';
import '../../data/models/shift.dart';
import '../../data/repositories/shift_repository.dart';
import '../auth/auth_providers.dart';
import '../auth/session_state.dart';

final openShiftProvider = FutureProvider.autoDispose<Shift?>((ref) async {
  final session = ref.watch(sessionStateProvider);
  if (session is! SessionReady || session.role != AppRole.driver) {
    return null;
  }
  return ref.watch(shiftRepositoryProvider).fetchOpenShift(session.profile.id);
});
