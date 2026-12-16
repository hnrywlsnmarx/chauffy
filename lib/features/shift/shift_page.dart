import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/action_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../core/utils/uuid.dart';
import '../../data/location_service.dart';
import '../../data/models/location_fix.dart';
import '../../data/models/pickup_arrival.dart';
import '../../data/models/shift.dart';
import '../../data/repositories/settings_repository.dart';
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
            ..invalidate(openShiftProvider)
            ..invalidate(openArrivalProvider)
            ..invalidate(appFeaturesProvider);
          try {
            await Future.wait([
              ref.read(openShiftProvider.future),
              ref.read(openArrivalProvider.future),
              ref.read(appFeaturesProvider.future),
            ]);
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

typedef _Recorded = ({DateTime at, String Function(String time) message});

class TripPanel extends ConsumerStatefulWidget {
  const TripPanel({super.key});

  @override
  ConsumerState<TripPanel> createState() => _TripPanelState();
}

class _TripPanelState extends ConsumerState<TripPanel> {
  _Phase _phase = _Phase.idle;
  String? _activeAction;
  String? _pendingStartId;
  String? _pendingArrivalId;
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

  Future<bool> _confirm({
    required String title,
    String? body,
    required String confirmKey,
  }) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: ValueKey(confirmKey),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmYes),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  void _showError(
    Object error,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) {
    final failure = classifyActionError(error);
    if (failure == ActionFailure.openTripExists ||
        failure == ActionFailure.tripFlagged) {
      _pendingStartId = null;
      _pendingArrivalId = null;
      ref.invalidate(openShiftProvider);
    }
    if (failure == ActionFailure.arrivalClosed) {
      ref.invalidate(openArrivalProvider);
    }
    if (failure == ActionFailure.featureDisabled) {
      _pendingArrivalId = null;
      ref.invalidate(appFeaturesProvider);
    }
    messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
  }

  Future<void> _recordWithLocation(
    String action,
    Future<_Recorded> Function(LocationFix location, AppLocalizations l10n)
    record,
  ) async {
    if (_phase != _Phase.idle) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _phase = _Phase.locating;
      _activeAction = action;
    });
    final location = await ref.read(locationServiceProvider).currentFix();
    if (!mounted) {
      return;
    }
    setState(() => _phase = _Phase.saving);
    try {
      final recorded = await record(location, l10n);
      if (!mounted) {
        return;
      }
      final text = recorded.message(formatClock(context, recorded.at));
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
      _showError(error, messenger, l10n);
    } finally {
      if (mounted) {
        setState(() => _phase = _Phase.idle);
      }
    }
  }

  Future<void> _arrive() =>
      _recordWithLocation('arrive', (location, l10n) async {
        final arrivalId = _pendingArrivalId ??= generateUuidV4();
        final saved = await ref
            .read(shiftRepositoryProvider)
            .arrive(
              arrivalId: arrivalId,
              deviceAt: DateTime.now(),
              location: location,
            );
        _pendingArrivalId = null;
        ref.invalidate(openArrivalProvider);
        return (at: saved.arrivedAt, message: l10n.arrivalRecorded);
      });

  Future<void> _startTrip() =>
      _recordWithLocation('start-trip', (location, l10n) async {
        final shiftId = _pendingStartId ??= generateUuidV4();
        final saved = await ref
            .read(shiftRepositoryProvider)
            .startShift(
              shiftId: shiftId,
              deviceAt: DateTime.now(),
              location: location,
            );
        _pendingStartId = null;
        ref
          ..invalidate(openShiftProvider)
          ..invalidate(openArrivalProvider);
        return (at: saved.startAt, message: l10n.tripStartRecorded);
      });

  Future<void> _dropOff(Shift shift) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.dropOffConfirmTitle,
      body: l10n.dropOffConfirmBody,
      confirmKey: 'confirm-drop-off',
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _recordWithLocation('drop-off', (location, l10n) async {
      final saved = await ref
          .read(shiftRepositoryProvider)
          .endShift(
            shiftId: shift.id,
            deviceAt: DateTime.now(),
            location: location,
          );
      ref.invalidate(openShiftProvider);
      return (at: saved.endAt ?? saved.startAt, message: l10n.dropOffRecorded);
    });
  }

  Future<void> _cancelArrival(PickupArrival arrival) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.cancelArrivalConfirm,
      confirmKey: 'confirm-cancel-arrival',
    );
    if (!confirmed || !mounted || _phase != _Phase.idle) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _phase = _Phase.saving;
      _activeAction = 'cancel-arrival';
    });
    try {
      await ref.read(shiftRepositoryProvider).cancelArrival(arrival.id);
      ref.invalidate(openArrivalProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.arrivalCancelled)));
    } catch (error) {
      _showError(error, messenger, l10n);
    } finally {
      if (mounted) {
        setState(() => _phase = _Phase.idle);
      }
    }
  }

  void _reload() {
    ref
      ..invalidate(openShiftProvider)
      ..invalidate(openArrivalProvider)
      ..invalidate(appFeaturesProvider);
  }

  _ActionButton _button(
    String action,
    String label,
    IconData icon,
    VoidCallback onPressed, {
    bool primary = true,
  }) {
    return _ActionButton(
      key: ValueKey(action),
      label: label,
      icon: icon,
      primary: primary,
      phase: _phase,
      active: _activeAction == action,
      onPressed: onPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(pickupRequestsProvider, (previous, next) {
      if (previous?.hasValue == true && next.hasValue) {
        ref.invalidate(openArrivalProvider);
      }
    });
    final l10n = AppLocalizations.of(context);
    final shift = ref.watch(openShiftProvider);
    final arrival = ref.watch(openArrivalProvider);
    final features = ref.watch(appFeaturesProvider);

    if (shift.hasError || arrival.hasError) {
      return _TripCard(
        icon: Icons.cloud_off_outlined,
        title: l10n.loadFailed,
        lines: const [],
        action: OutlinedButton(onPressed: _reload, child: Text(l10n.retry)),
      );
    }
    if (!shift.hasValue ||
        !arrival.hasValue ||
        features.isLoading && !features.hasValue) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (shift.value case final openShift?) {
      return _TripCard(
        key: const ValueKey('trip-open'),
        icon: Icons.route,
        title: l10n.tripOpenTitle,
        lines: [
          l10n.tripStartedAt(formatClock(context, openShift.startAt)),
          formatElapsed(l10n, DateTime.now().difference(openShift.startAt)),
        ],
        highlightSecondLine: true,
        action: _button(
          'drop-off',
          l10n.dropOffButton,
          Icons.flag_outlined,
          () => _dropOff(openShift),
        ),
      );
    }

    if (arrival.value case final openArrival?) {
      return _TripCard(
        key: const ValueKey('trip-arrived'),
        icon: Icons.where_to_vote_outlined,
        title: l10n.arrivedTitle,
        lines: [
          l10n.arrivedAt(formatClock(context, openArrival.arrivedAt)),
          formatElapsed(l10n, DateTime.now().difference(openArrival.arrivedAt)),
          l10n.arrivedBody,
        ],
        highlightSecondLine: true,
        action: _button(
          'start-trip',
          l10n.startTripButton,
          Icons.hail,
          _startTrip,
        ),
        secondaryAction: _button(
          'cancel-arrival',
          l10n.cancelArrivalButton,
          Icons.undo,
          () => _cancelArrival(openArrival),
          primary: false,
        ),
      );
    }

    if (!(features.value?.arrival ?? true)) {
      return _TripCard(
        key: const ValueKey('trip-ready'),
        icon: Icons.directions_car_filled_outlined,
        title: l10n.tripReadyTitle,
        lines: const [],
        action: _button(
          'start-trip',
          l10n.startTripButton,
          Icons.hail,
          _startTrip,
        ),
      );
    }

    return _TripCard(
      key: const ValueKey('trip-ready'),
      icon: Icons.directions_car_filled_outlined,
      title: l10n.tripReadyTitle,
      lines: [l10n.tripReadyBody],
      action: _button(
        'arrive',
        l10n.arriveButton,
        Icons.where_to_vote_outlined,
        _arrive,
      ),
      secondaryAction: _button(
        'start-trip',
        l10n.startTripButton,
        Icons.hail,
        _startTrip,
        primary: false,
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    super.key,
    required this.icon,
    required this.title,
    required this.lines,
    required this.action,
    this.secondaryAction,
    this.highlightSecondLine = false,
  });

  final IconData icon;
  final String title;
  final List<String> lines;
  final Widget action;
  final Widget? secondaryAction;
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
          if (secondaryAction case final secondary?) ...[
            const SizedBox(height: 12),
            secondary,
          ],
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
    required this.primary,
    required this.phase,
    required this.active,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool primary;
  final _Phase phase;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = phase != _Phase.idle;
    final child = busy && active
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
            children: [
              Icon(icon),
              const SizedBox(width: 10),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );
    if (primary) {
      return FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
        child: child,
      );
    }
    return OutlinedButton(
      onPressed: busy ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
      ),
      child: child,
    );
  }
}
