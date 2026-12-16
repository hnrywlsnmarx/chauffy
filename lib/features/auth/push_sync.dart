import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_role.dart';
import '../../data/push/push_registrar.dart';
import '../../data/push/push_service.dart';
import 'auth_providers.dart';
import 'session_state.dart';

const _pushRoles = {AppRole.driver, AppRole.director};

final pushSyncProvider = Provider<void>((ref) {
  final session = ref.watch(sessionStateProvider);
  if (session is SessionReady && _pushRoles.contains(session.role)) {
    unawaited(
      ref
          .read(pushRegistrarProvider)
          .start()
          .catchError(
            (Object error) => debugPrint('push registration failed: $error'),
          ),
    );
  }
});

final foregroundPushProvider = StreamProvider<PushMessage>((ref) {
  return ref.watch(pushServiceProvider).foregroundMessages;
});
