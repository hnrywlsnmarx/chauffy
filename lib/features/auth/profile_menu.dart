import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/language_switch.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_role.dart';
import '../../l10n/app_localizations.dart';
import 'auth_providers.dart';
import 'session_state.dart';
import 'sign_out.dart';

String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2);
  final initials = parts.map((part) => part.characters.first).join();
  return initials.isEmpty ? '?' : initials.toUpperCase();
}

String roleLabel(AppLocalizations l10n, AppRole role) => switch (role) {
  AppRole.driver => l10n.roleDriver,
  AppRole.director => l10n.roleDirector,
  AppRole.admin => l10n.roleAdmin,
};

class ProfileMenuButton extends ConsumerWidget {
  const ProfileMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionStateProvider);
    final name = session is SessionReady ? session.profile.fullName : '';
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        key: const ValueKey('profile-menu'),
        tooltip: AppLocalizations.of(context).accountMenu,
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          backgroundColor: AppColors.background,
          builder: (_) => _ProfileSheet(onSignOut: () => signOut(context, ref)),
        ),
        icon: _Avatar(initials: initialsOf(name), radius: 17),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.radius});

  final String initials;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.background,
          fontWeight: FontWeight.w600,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }
}

class _ProfileSheet extends ConsumerWidget {
  const _ProfileSheet({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(sessionStateProvider);
    final ready = session is SessionReady ? session : null;
    final name = ready?.profile.fullName ?? '';
    final error = Theme.of(context).colorScheme.error;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Avatar(initials: initialsOf(name), radius: 26),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (ready != null)
                        Text(
                          roleLabel(l10n, ready.role),
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.language, color: AppColors.muted),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(l10n.languageLabel, style: textTheme.bodyLarge),
                ),
                const LanguageSwitch(),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            ListTile(
              key: const ValueKey('profile-sign-out'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.logout, color: error),
              title: Text(
                l10n.signOut,
                style: TextStyle(color: error, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.of(context).pop();
                onSignOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
