import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'push_service.dart';

abstract interface class ForegroundNotifier {
  Future<void> show(PushMessage message);
}

class DisabledForegroundNotifier implements ForegroundNotifier {
  const DisabledForegroundNotifier();

  @override
  Future<void> show(PushMessage message) async {}
}

class AndroidForegroundNotifier implements ForegroundNotifier {
  const AndroidForegroundNotifier();

  static const channel = MethodChannel('com.arthurion.chauffy/notifications');

  @override
  Future<void> show(PushMessage message) async {
    final title = message.title ?? '';
    final body = message.body ?? '';
    if (title.isEmpty && body.isEmpty) {
      return;
    }
    try {
      await channel.invokeMethod<bool>('show', {'title': title, 'body': body});
    } on PlatformException catch (error) {
      debugPrint('foreground notification failed: $error');
    } on MissingPluginException catch (error) {
      debugPrint('foreground notification failed: $error');
    }
  }
}

final foregroundNotifierProvider = Provider<ForegroundNotifier>(
  (ref) => const DisabledForegroundNotifier(),
);
