import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/push/foreground_notifier.dart';
import 'features/auth/language_sync.dart';
import 'features/auth/profile_recheck.dart';
import 'features/auth/push_sync.dart';
import 'l10n/app_localizations.dart';

final _theme = buildAppTheme();
final _messengerKey = GlobalKey<ScaffoldMessengerState>();

class ChauffyApp extends ConsumerWidget {
  const ChauffyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(profileLanguageSyncProvider);
    ref.watch(pushSyncProvider);
    ref.watch(profileResumeRecheckProvider);
    ref.listen(foregroundPushProvider, (_, next) {
      final message = next.value;
      if (message != null) {
        unawaited(ref.read(foregroundNotifierProvider).show(message));
      }
      final text = [
        message?.title,
        message?.body,
      ].whereType<String>().where((part) => part.isNotEmpty).join('\n');
      if (text.isEmpty) {
        return;
      }
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
        ),
      );
    });
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: _theme,
      locale: ref.watch(localeControllerProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
