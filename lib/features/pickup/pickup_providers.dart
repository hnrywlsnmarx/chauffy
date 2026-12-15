import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/pickup_request.dart';
import '../../data/repositories/pickup_repository.dart';
import '../auth/auth_providers.dart';
import '../auth/session_state.dart';

final pickupRequestsProvider = StreamProvider.autoDispose<List<PickupRequest>>((
  ref,
) {
  final session = ref.watch(sessionStateProvider);
  if (session is! SessionReady) {
    return Stream.value(const []);
  }
  return ref.watch(pickupRepositoryProvider).watchRecent();
});
