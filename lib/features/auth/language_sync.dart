import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/locale_controller.dart';
import '../../data/repositories/profile_repository.dart';
import 'auth_providers.dart';
import 'session_state.dart';

final profileLanguageSyncProvider = Provider<void>((ref) {
  final session = ref.watch(sessionStateProvider);
  final locale = ref.watch(localeControllerProvider);
  if (session is! SessionReady) {
    return;
  }
  final repository = ref.read(profileRepositoryProvider);
  unawaited(
    repository.setLanguage(locale.languageCode).catchError((Object _) {}),
  );
});
