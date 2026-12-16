import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PushMessage {
  const PushMessage({this.title, this.body, this.event});

  final String? title;
  final String? body;
  final String? event;
}

abstract interface class PushService {
  bool get isAvailable;
  String get platform;
  Stream<String> get registrations;
  Stream<PushMessage> get foregroundMessages;
  Future<void> requestPermission();
  Future<void> register();
  Future<void> unregister();
}

class DisabledPushService implements PushService {
  const DisabledPushService();

  @override
  bool get isAvailable => false;

  @override
  String get platform => 'android';

  @override
  Stream<String> get registrations => const Stream.empty();

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> register() async {}

  @override
  Future<void> unregister() async {}
}

class LatestRegistration {
  LatestRegistration(Stream<String> refreshed) {
    refreshed.listen(add);
  }

  final _updates = StreamController<String>.broadcast();
  String? _latest;

  String? get latest => _latest;

  void add(String target) {
    _latest = target;
    _updates.add(target);
  }

  void clear() => _latest = null;

  Stream<String> get stream => Stream.multi((controller) {
    final latest = _latest;
    if (latest != null) {
      controller.add(latest);
    }
    final subscription = _updates.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = subscription.cancel;
  });
}

class FirebasePushService implements PushService {
  FirebasePushService._(this._messaging)
    // ignore: deprecated_member_use
    : _registration = LatestRegistration(_messaging.onTokenRefresh);

  final FirebaseMessaging _messaging;
  final LatestRegistration _registration;

  static Future<PushService> create() async {
    if (!Platform.isAndroid) {
      return const DisabledPushService();
    }
    try {
      await Firebase.initializeApp();
      return FirebasePushService._(FirebaseMessaging.instance);
    } on Object {
      return const DisabledPushService();
    }
  }

  @override
  bool get isAvailable => true;

  @override
  String get platform => 'android';

  @override
  Stream<String> get registrations => _registration.stream;

  @override
  Stream<PushMessage> get foregroundMessages => FirebaseMessaging.onMessage.map(
    (message) => PushMessage(
      title: message.notification?.title,
      body: message.notification?.body,
      event: message.data['event'] as String?,
    ),
  );

  @override
  Future<void> requestPermission() async {
    await _messaging.requestPermission();
  }

  @override
  Future<void> register() async {
    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    if (token != null && token.isNotEmpty) {
      _registration.add(token);
    }
  }

  @override
  Future<void> unregister() async {
    _registration.clear();
    // ignore: deprecated_member_use
    await _messaging.deleteToken();
  }
}

final pushServiceProvider = Provider<PushService>(
  (ref) => const DisabledPushService(),
);
