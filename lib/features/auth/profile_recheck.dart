import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/profile.dart';
import '../../data/repositories/profile_repository.dart';
import 'auth_providers.dart';

bool profileAccessChanged(Profile? before, Profile? after) {
  return before?.id != after?.id ||
      before?.isActive != after?.isActive ||
      before?.role != after?.role;
}

final profileRecheckProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final userId = ref.read(currentUserIdProvider).value;
    if (userId == null || !ref.read(currentProfileProvider).hasValue) {
      return;
    }
    final Profile? fresh;
    try {
      fresh = await ref.read(profileRepositoryProvider).fetchById(userId);
    } catch (error) {
      debugPrint('profile recheck failed: $error');
      return;
    }
    final current = ref.read(currentProfileProvider);
    if (ref.read(currentUserIdProvider).value != userId || !current.hasValue) {
      return;
    }
    if (profileAccessChanged(current.value, fresh)) {
      ref.invalidate(currentProfileProvider);
    }
  };
});

final profileResumeRecheckProvider = Provider<void>((ref) {
  final recheck = ref.watch(profileRecheckProvider);
  final listener = AppLifecycleListener(onResume: () => unawaited(recheck()));
  ref.onDispose(listener.dispose);
});
