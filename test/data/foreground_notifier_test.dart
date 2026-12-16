import 'package:chauffy/data/push/foreground_notifier.dart';
import 'package:chauffy/data/push/push_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(AndroidForegroundNotifier.channel, (
      call,
    ) async {
      calls.add(call);
      return true;
    });
  });

  tearDown(
    () => messenger.setMockMethodCallHandler(
      AndroidForegroundNotifier.channel,
      null,
    ),
  );

  test('sends title and body to the native channel', () async {
    await const AndroidForegroundNotifier().show(
      const PushMessage(title: 'Driver has arrived', body: 'Budi arrived.'),
    );

    expect(calls.single.method, 'show');
    expect(calls.single.arguments, {
      'title': 'Driver has arrived',
      'body': 'Budi arrived.',
    });
  });

  test('skips a message without title and body', () async {
    await const AndroidForegroundNotifier().show(const PushMessage());

    expect(calls, isEmpty);
  });

  test('a platform failure does not throw', () async {
    messenger.setMockMethodCallHandler(
      AndroidForegroundNotifier.channel,
      (call) async => throw PlatformException(code: 'denied'),
    );

    await const AndroidForegroundNotifier().show(
      const PushMessage(title: 'x', body: 'y'),
    );
  });
}
