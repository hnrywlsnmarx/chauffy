import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/app_role.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../auth/profile_menu.dart';
import '../auth/session_state.dart';
import '../pickup/pickup_providers.dart';
import '../pickup/request_pickup_card.dart';

class SummaryPage extends ConsumerWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionStateProvider);
    final isDirector =
        session is SessionReady && session.role == AppRole.director;
    final pickupRequestEnabled =
        ref.watch(appFeaturesProvider).value?.pickupRequest ?? true;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.summaryTitle),
        actions: const [ProfileMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref
          ..invalidate(pickupRequestsProvider)
          ..invalidate(appFeaturesProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (isDirector && pickupRequestEnabled) ...[
              const RequestPickupCard(),
              const SizedBox(height: 16),
            ],
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bar_chart_rounded, color: AppColors.muted),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.summaryComingSoon,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
