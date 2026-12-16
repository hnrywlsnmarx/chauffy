import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'push_service.dart';
import 'push_token_repository.dart';

class PushRegistrar {
  PushRegistrar(this._push, this._repository);

  final PushService _push;
  final PushTokenRepository Function() _repository;
  String? _target;
  StreamSubscription<String>? _registrations;

  String? get target => _target;
  bool get isActive => _registrations != null;

  Future<void> start() async {
    if (!_push.isAvailable || _registrations != null) {
      return;
    }
    _registrations = _push.registrations.listen(
      (target) => unawaited(
        _store(target).catchError(
          (Object error) => debugPrint('push token save failed: $error'),
        ),
      ),
    );
    await _push.requestPermission();
    await _push.register();
  }

  Future<void> _store(String target) async {
    if (_registrations == null) {
      return;
    }
    _target = target;
    await _repository().register(target, _push.platform);
  }

  Future<void> stop() async {
    if (_registrations == null) {
      return;
    }
    await _registrations?.cancel();
    _registrations = null;
    final target = _target;
    _target = null;
    try {
      if (target != null) {
        await _repository().unregister(target);
      }
    } finally {
      await _push.unregister();
    }
  }
}

final pushRegistrarProvider = Provider<PushRegistrar>((ref) {
  return PushRegistrar(
    ref.watch(pushServiceProvider),
    () => ref.read(pushTokenRepositoryProvider),
  );
});
