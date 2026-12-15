import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/profile_repository.dart';
import 'session_state.dart';

final currentUserIdProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).userIdChanges();
});

final currentProfileProvider = FutureProvider<Profile?>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) {
    return null;
  }
  return ref.watch(profileRepositoryProvider).fetchById(userId);
});

final sessionStateProvider = Provider<SessionState>((ref) {
  return switch (ref.watch(currentUserIdProvider)) {
    AsyncData(value: null) => const SessionSignedOut(),
    AsyncData() => _profileSession(ref.watch(currentProfileProvider)),
    AsyncError(:final error) => SessionFailure(error),
    AsyncLoading() => const SessionLoading(),
  };
});

SessionState _profileSession(AsyncValue<Profile?> profile) {
  return switch (profile) {
    AsyncData(:final value) => sessionFromProfile(value),
    AsyncError(:final error) => SessionFailure(error),
    AsyncLoading() => const SessionLoading(),
  };
}

void reloadSession(WidgetRef ref) {
  ref.invalidate(currentUserIdProvider);
  ref.invalidate(currentProfileProvider);
}
