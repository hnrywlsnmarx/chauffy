import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../attendance/attendance_page.dart';
import '../attendance/attendance_providers.dart';
import '../auth/profile_menu.dart';
import '../shift/shift_page.dart';
import '../shift/shift_providers.dart';

enum _Tab { attendance, tripLog }

class DriverHomePage extends ConsumerStatefulWidget {
  const DriverHomePage({super.key});

  @override
  ConsumerState<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends ConsumerState<DriverHomePage> {
  _Tab _selected = _Tab.attendance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final features =
        ref.watch(appFeaturesProvider).value ?? const AppFeatures();
    final attendanceOpen =
        ref.watch(todayAttendanceProvider).value?.isClockedOut == false;
    final tripOpen = ref.watch(openShiftProvider).value != null;

    final tabs = [
      if (features.attendance || attendanceOpen) _Tab.attendance,
      if (features.tripLog || tripOpen) _Tab.tripLog,
    ];
    if (tabs.isEmpty) {
      return const _NoFeaturesPage();
    }
    if (tabs.length == 1) {
      return _page(tabs.single);
    }

    final selected = tabs.contains(_selected) ? _selected : tabs.first;
    return Scaffold(
      body: IndexedStack(
        index: tabs.indexOf(selected),
        children: [for (final tab in tabs) _page(tab)],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabs.indexOf(selected),
        onDestinationSelected: (index) {
          setState(() => _selected = tabs[index]);
          ref.invalidate(appFeaturesProvider);
        },
        destinations: [
          for (final tab in tabs)
            switch (tab) {
              _Tab.attendance => NavigationDestination(
                key: const ValueKey('nav-attendance'),
                icon: const Icon(Icons.fingerprint),
                selectedIcon: const Icon(Icons.fingerprint),
                label: l10n.navAttendance,
              ),
              _Tab.tripLog => NavigationDestination(
                key: const ValueKey('nav-trip-log'),
                icon: const Icon(Icons.route_outlined),
                selectedIcon: const Icon(Icons.route),
                label: l10n.navTripLog,
              ),
            },
        ],
      ),
    );
  }

  Widget _page(_Tab tab) => switch (tab) {
    _Tab.attendance => const AttendancePage(),
    _Tab.tripLog => const ShiftPage(),
  };
}

class _NoFeaturesPage extends ConsumerWidget {
  const _NoFeaturesPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const ValueKey('no-features'),
      appBar: AppBar(actions: const [ProfileMenuButton()]),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(appFeaturesProvider),
        child: ListView(
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 80),
            const Icon(
              Icons.toggle_off_outlined,
              size: 64,
              color: AppColors.hint,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noFeaturesTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.noFeaturesBody,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
