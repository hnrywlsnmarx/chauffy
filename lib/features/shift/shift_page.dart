import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/action_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../core/utils/uuid.dart';
import '../../data/location_service.dart';
import '../../data/models/shift.dart';
import '../../data/repositories/shift_repository.dart';
import '../../l10n/app_localizations.dart';
import '../auth/profile_menu.dart';
import '../pickup/pickup_providers.dart';
import 'shift_providers.dart';

class ShiftPage extends ConsumerWidget {
  const ShiftPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shiftTitle),
        actions: const [ProfileMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(pickupRequestsProvider)
            ..invalidate(openShiftProvider);
          try {
            await ref.read(openShiftProvider.future);
          } on Exception {
            return;
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: const [_PendingRequests(), TripPanel()],
        ),
      ),
    );
  }
}

class _PendingRequests extends ConsumerWidget {
  const _PendingRequests();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final requests = ref.watch(pickupRequestsProvider).value ?? const [];
    final pending = requests.where((request) => request.isPending).toList();
    if (pending.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        key: const ValueKey('pending-requests'),
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.attention,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.notifications_active, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.pickupRequestedTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  for (final request in pending) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.requestedAt(formatClock(context, request.createdAt)),
                    ),
                    if (request.note case final note?)
                      Text(
                        note,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Phase { idle, locating, saving }

class TripPanel extends ConsumerStatefulWidget {
  const TripPanel({super.key});

  @override
  ConsumerState<TripPanel> createState() => _TripPanelState();
}

class _TripPanelState extends ConsumerState<TripPanel> {
  _Phase _phase = _Phase.idle;
  String? _pendingStartId;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _confirmDropOff(Shift shift) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.dropOffConfirmTitle),
        content: Text(l10n.dropOffConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-drop-off'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmYes),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _record(shift);
    }
  }

  Future<void> _record(Shift? openShift) async {
    if (_phase != _Phase.idle) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _phase = _Phase.locating);
    final location = await ref.read(locationServiceProvider).currentFix();
    if (!mounted) {
      return;
    }
    setState(() => _phase = _Phase.saving);
    final repository = ref.read(shiftRepositoryProvider);
    try {
      final Shift saved;
      if (openShift == null) {
        final shiftId = _pendingStartId ??= generateUuidV4();
        saved = await repository.startShift(
          shiftId: shiftId,
          deviceAt: DateTime.now(),
          location: location,
        );
        _pendingStartId = null;
      } else {
        saved = await repository.endShift(
          shiftId: openShift.id,
          deviceAt: DateTime.now(),
          location: location,
        );
      }
      ref.invalidate(openShiftProvider);
      if (!mounted) {
        return;
      }
      final time = formatClock(context, saved.endAt ?? saved.startAt);
      final text = openShift == null
          ? l10n.pickUpRecorded(time)
          : l10n.dropOffRecorded(time);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            location.hasCoordinates
                ? text
                : '$text ${l10n.recordedWithoutLocation}',
          ),
        ),
      );
    } catch (error) {
      final failure = classifyActionError(error);
      if (failure == ActionFailure.openTripExists ||
          failure == ActionFailure.tripFlagged) {
        _pendingStartId = null;
        ref.invalidate(openShiftProvider);
      }
      messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    } finally {
      if (mounted) {
        setState(() => _phase = _Phase.idle);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(openShiftProvider)) {
      AsyncData(value: final shift?) => _TripCard(
        key: const ValueKey('trip-open'),
        icon: Icons.route,
        title: l10n.tripOpenTitle,
        lines: [
          l10n.tripStartedAt(formatClock(context, shift.startAt)),
          formatElapsed(l10n, DateTime.now().difference(shift.startAt)),
        ],
        highlightSecondLine: true,
        action: _ActionButton(
          key: const ValueKey('drop-off'),
          label: l10n.dropOffButton,
          icon: Icons.flag_outlined,
          phase: _phase,
          onPressed: () => _confirmDropOff(shift),
        ),
      ),
      AsyncData() => _TripCard(
        key: const ValueKey('trip-ready'),
        icon: Icons.directions_car_filled_outlined,
        title: l10n.tripReadyTitle,
        lines: [l10n.tripReadyBody],
        action: _ActionButton(
          key: const ValueKey('pick-up'),
          label: l10n.pickUpButton,
          icon: Icons.hail,
          phase: _phase,
          onPressed: () => _record(null),
        ),
      ),
      AsyncError() => _TripCard(
        icon: Icons.cloud_off_outlined,
        title: l10n.loadFailed,
        lines: const [],
        action: OutlinedButton(
          onPressed: () => ref.invalidate(openShiftProvider),
          child: Text(l10n.retry),
        ),
      ),
      AsyncLoading() => const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    super.key,
    required this.icon,
    required this.title,
    required this.lines,
    required this.action,
    this.highlightSecondLine = false,
  });

  final IconData icon;
  final String title;
  final List<String> lines;
  final Widget action;
  final bool highlightSecondLine;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: const BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final (index, line) in lines.indexed) ...[
            const SizedBox(height: 6),
            Text(
              line,
              textAlign: TextAlign.center,
              style: highlightSecondLine && index == 1
                  ? textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    )
                  : textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 28),
          action,
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.phase,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final _Phase phase;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = phase != _Phase.idle;
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
      child: busy
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                const SizedBox(width: 12),
                Text(
                  phase == _Phase.locating ? l10n.gettingLocation : l10n.saving,
                ),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(icon), const SizedBox(width: 10), Text(label)],
            ),
    );
  }
}
