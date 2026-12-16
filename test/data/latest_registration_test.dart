import 'dart:async';

import 'package:chauffy/data/push/push_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StreamController<String> refreshed;
  late LatestRegistration registration;

  setUp(() {
    refreshed = StreamController<String>.broadcast();
    registration = LatestRegistration(refreshed.stream);
  });

  tearDown(() => refreshed.close());

  test('replays a token that arrived before anyone listened', () async {
    registration.add('token-early');

    final received = <String>[];
    final subscription = registration.stream.listen(received.add);
    await pumpEventQueue();

    expect(received, ['token-early']);
    await subscription.cancel();
  });

  test('forwards refreshed tokens after the replay', () async {
    registration.add('token-1');

    final received = <String>[];
    final subscription = registration.stream.listen(received.add);
    refreshed.add('token-2');
    await pumpEventQueue();

    expect(received, ['token-1', 'token-2']);
    expect(registration.latest, 'token-2');
    await subscription.cancel();
  });

  test('a refresh before anyone listened is replayed', () async {
    refreshed.add('token-refreshed');
    await pumpEventQueue();

    final received = <String>[];
    final subscription = registration.stream.listen(received.add);
    await pumpEventQueue();

    expect(received, ['token-refreshed']);
    await subscription.cancel();
  });

  test('the same token is emitted again on every add', () async {
    final received = <String>[];
    final subscription = registration.stream.listen(received.add);
    registration.add('token-1');
    registration.add('token-1');
    await pumpEventQueue();

    expect(received, ['token-1', 'token-1']);
    await subscription.cancel();
  });

  test('emits nothing on listen when nothing was registered', () async {
    final received = <String>[];
    final subscription = registration.stream.listen(received.add);
    await pumpEventQueue();

    expect(received, isEmpty);
    await subscription.cancel();
  });

  test('clear drops the cached token', () async {
    registration.add('token-1');
    registration.clear();

    final received = <String>[];
    final subscription = registration.stream.listen(received.add);
    await pumpEventQueue();

    expect(received, isEmpty);
    expect(registration.latest, isNull);
    await subscription.cancel();
  });
}
