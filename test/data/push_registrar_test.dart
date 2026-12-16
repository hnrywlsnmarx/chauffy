import 'dart:async';

import 'package:chauffy/data/push/push_registrar.dart';
import 'package:chauffy/data/push/push_service.dart';
import 'package:chauffy/data/push/push_token_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePushService implements PushService {
  FakePushService({this.isAvailable = true});

  @override
  final bool isAvailable;

  final _registrations = StreamController<String>.broadcast();
  final calls = <String>[];

  void emit(String target) => _registrations.add(target);

  @override
  String get platform => 'android';

  @override
  Stream<String> get registrations => _registrations.stream;

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  Future<void> requestPermission() async => calls.add('permission');

  @override
  Future<void> register() async => calls.add('register');

  @override
  Future<void> unregister() async => calls.add('unregister');
}

class FakePushTokenRepository implements PushTokenRepository {
  final registered = <String>[];
  final unregistered = <String>[];
  bool failUnregister = false;

  @override
  Future<void> register(String token, String platform) async {
    registered.add('$token:$platform');
  }

  @override
  Future<void> unregister(String token) async {
    if (failUnregister) {
      throw Exception('offline');
    }
    unregistered.add(token);
  }
}

void main() {
  late FakePushService push;
  late FakePushTokenRepository repository;
  late PushRegistrar registrar;

  setUp(() {
    push = FakePushService();
    repository = FakePushTokenRepository();
    registrar = PushRegistrar(push, () => repository);
  });

  test('does nothing when push is unavailable', () async {
    final disabled = PushRegistrar(
      FakePushService(isAvailable: false),
      () => repository,
    );
    await disabled.start();
    expect(disabled.isActive, isFalse);
    await disabled.stop();
    expect(repository.registered, isEmpty);
  });

  test('start asks permission, registers and stores each target', () async {
    await registrar.start();
    expect(push.calls, ['permission', 'register']);
    push.emit('fid-1');
    await pumpEventQueue();
    push.emit('fid-2');
    await pumpEventQueue();
    expect(repository.registered, ['fid-1:android', 'fid-2:android']);
    expect(registrar.target, 'fid-2');
  });

  test('start is idempotent', () async {
    await registrar.start();
    await registrar.start();
    expect(push.calls, ['permission', 'register']);
  });

  test('stop unregisters backend and device, then ignores events', () async {
    await registrar.start();
    push.emit('fid-1');
    await pumpEventQueue();
    await registrar.stop();
    expect(repository.unregistered, ['fid-1']);
    expect(push.calls.last, 'unregister');
    expect(registrar.isActive, isFalse);
    push.emit('fid-2');
    await pumpEventQueue();
    expect(repository.registered, ['fid-1:android']);
  });

  test('stop still unregisters the device when backend fails', () async {
    repository.failUnregister = true;
    await registrar.start();
    push.emit('fid-1');
    await pumpEventQueue();
    await expectLater(registrar.stop(), throwsException);
    expect(push.calls.last, 'unregister');
    expect(registrar.isActive, isFalse);
  });

  test('can start again after stop', () async {
    await registrar.start();
    await registrar.stop();
    await registrar.start();
    expect(push.calls, [
      'permission',
      'register',
      'unregister',
      'permission',
      'register',
    ]);
  });
}
