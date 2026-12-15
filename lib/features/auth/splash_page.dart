import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/language_switch.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'auth_providers.dart';
import 'session_state.dart';
import 'sign_out.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionStateProvider);
    final failed = session is SessionFailure;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (failed)
              const Padding(
                padding: EdgeInsets.fromLTRB(28, 12, 20, 0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: LanguageSwitch(),
                ),
              ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        AppAssets.driverIllustration,
                        height: 120,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(height: 32),
                      if (failed)
                        const _FailureView()
                      else
                        const CircularProgressIndicator(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FailureView extends ConsumerWidget {
  const _FailureView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.sessionLoadFailedTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.sessionLoadFailedBody,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () => reloadSession(ref),
          child: Text(l10n.retry),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => signOut(context, ref),
          child: Text(l10n.signOut),
        ),
      ],
    );
  }
}
