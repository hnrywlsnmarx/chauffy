import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/action_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../core/utils/uuid.dart';
import '../../data/models/attendance.dart';
import '../../data/models/rest_status.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../auth/profile_menu.dart';
import 'attendance_providers.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendanceTitle),
        actions: const [ProfileMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(todayAttendanceProvider)
            ..invalidate(todayRestProvider);
          try {
            await (
              ref.read(todayAttendanceProvider.future),
              ref.read(todayRestProvider.future),
            ).wait;
          } on Object {
            return;
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: const [AttendancePanel()],
        ),
      ),
    );
  }
}

class AttendancePanel extends ConsumerStatefulWidget {
  const AttendancePanel({super.key});

  @override
  ConsumerState<AttendancePanel> createState() => _AttendancePanelState();
}

class _AttendancePanelState extends ConsumerState<AttendancePanel> {
  bool _saving = false;
  String? _pendingId;
  String? _pendingRestId;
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
    required String body,
    required Key confirmKey,
  }) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: confirmKey,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmYes),
          ),
        ],
      ),
    );
    return confirmed == true && mounted;
  }

  Future<void> _clockIn() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.clockInConfirmTitle,
      body: l10n.clockInConfirmBody,
      confirmKey: const ValueKey('confirm-clock-in'),
    );
    if (!confirmed) {
      return;
    }
    await _record((repository, l10n) async {
      final id = _pendingId ??= generateUuidV4();
      final saved = await repository.clockIn(
        attendanceId: id,
        deviceAt: DateTime.now(),
      );
      _pendingId = null;
      return (at: saved.clockInAt, message: l10n.clockInRecorded);
    });
  }

  Future<void> _clockOut(Attendance attendance) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.clockOutConfirmTitle,
      body: l10n.clockOutConfirmBody,
      confirmKey: const ValueKey('confirm-clock-out'),
    );
    if (!confirmed) {
      return;
    }
    await _record((repository, l10n) async {
      final saved = await repository.clockOut(
        attendanceId: attendance.id,
        deviceAt: DateTime.now(),
      );
      return (
        at: saved.clockOutAt ?? saved.clockInAt,
        message: l10n.clockOutRecorded,
      );
    });
  }

  Future<void> _markRest() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.restConfirmTitle,
      body: l10n.restConfirmBody,
      confirmKey: const ValueKey('confirm-rest'),
    );
    if (!confirmed) {
      return;
    }
    await _record((repository, l10n) async {
      final id = _pendingRestId ??= generateUuidV4();
      final now = DateTime.now();
      await repository.markRest(restId: id, deviceAt: now);
      _pendingRestId = null;
      return (at: now, message: (_) => l10n.restRecorded);
    });
  }

  Future<void> _cancelRest(String restId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.cancelRestConfirmTitle,
      body: l10n.cancelRestConfirmBody,
      confirmKey: const ValueKey('confirm-cancel-rest'),
    );
    if (!confirmed) {
      return;
    }
    await _record((repository, l10n) async {
      await repository.cancelRest(restId);
      return (at: DateTime.now(), message: (_) => l10n.restCancelled);
    });
  }

  Future<void> _record(
    Future<({DateTime at, String Function(String time) message})> Function(
      AttendanceRepository repository,
      AppLocalizations l10n,
    )
    action,
  ) async {
    if (_saving) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final recorded = await action(
        ref.read(attendanceRepositoryProvider),
        l10n,
      );
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(recorded.message(formatClock(context, recorded.at))),
        ),
      );
    } catch (error) {
      final failure = classifyActionError(error);
      if (failure == ActionFailure.alreadyClockedIn ||
          failure == ActionFailure.attendanceDayEnded) {
        _pendingId = null;
        _pendingRestId = null;
      }
      if (failure == ActionFailure.alreadyRested ||
          failure == ActionFailure.restNotWorkingDay ||
          failure == ActionFailure.restOnLeave) {
        _pendingRestId = null;
      }
      if (failure == ActionFailure.featureDisabled) {
        ref.invalidate(appFeaturesProvider);
      }
      messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    } finally {
      ref
        ..invalidate(todayAttendanceProvider)
        ..invalidate(todayRestProvider);
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayAttendanceProvider);
    final restToday = ref.watch(todayRestProvider);

    if ((today.hasError && !today.hasValue) ||
        (restToday.hasError && !restToday.hasValue)) {
      return _AttendanceView(
        title: l10n.loadFailed,
        lines: const [],
        button: OutlinedButton(
          onPressed: () => ref
            ..invalidate(todayAttendanceProvider)
            ..invalidate(todayRestProvider),
          child: Text(l10n.retry),
        ),
      );
    }
    if (!today.hasValue || !restToday.hasValue) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final attendance = today.value;
    final rest =
        restToday.value ??
        const RestStatus(isWorkingDay: false, onLeave: false);
    final restId = rest.restId;
    final clockOutAt = attendance?.clockOutAt;
    final canClockIn = attendance == null && restId == null;
    final canClockOut = attendance != null && clockOutAt == null;
    final canRest =
        attendance == null &&
        restId == null &&
        rest.isWorkingDay &&
        !rest.onLeave;
    final restHint = attendance != null || restId != null
        ? null
        : !rest.isWorkingDay
        ? l10n.restOnlyWorkingDays
        : rest.onLeave
        ? l10n.restOnLeaveToday
        : null;

    final buttons = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _RoundButton(
                key: const ValueKey('clock-in'),
                label: l10n.clockInButton,
                icon: Icons.login,
                color: AppColors.primary,
                busy: canClockIn && _saving,
                onPressed: canClockIn ? _clockIn : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _RoundButton(
                key: const ValueKey('clock-out'),
                label: l10n.clockOutButton,
                icon: Icons.logout,
                color: const Color(0xFFB3261E),
                busy: canClockOut && _saving,
                onPressed: canClockOut ? () => _clockOut(attendance) : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        if (restId != null)
          OutlinedButton.icon(
            key: const ValueKey('cancel-rest'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: _saving ? null : () => _cancelRest(restId),
            icon: const Icon(Icons.undo),
            label: Text(l10n.cancelRestButton),
          )
        else
          FilledButton.tonalIcon(
            key: const ValueKey('rest'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: canRest && !_saving ? _markRest : null,
            icon: const Icon(Icons.hotel),
            label: Text(l10n.restButton),
          ),
        if (restHint != null) ...[
          const SizedBox(height: 8),
          Text(
            restHint,
            key: const ValueKey('rest-hint'),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
        ],
      ],
    );

    final restedAt = rest.restedAt;
    if (restId != null) {
      return _AttendanceView(
        key: const ValueKey('attendance-resting'),
        title: l10n.attendanceRestingTitle,
        lines: [
          if (restedAt != null) l10n.restedAt(formatClock(context, restedAt)),
        ],
        button: buttons,
      );
    }

    if (attendance == null) {
      return _AttendanceView(
        key: const ValueKey('attendance-ready'),
        title: l10n.attendanceReadyTitle,
        lines: [l10n.attendanceReadyBody],
        button: buttons,
      );
    }

    if (clockOutAt == null) {
      return _AttendanceView(
        key: const ValueKey('attendance-open'),
        title: l10n.attendanceOpenTitle,
        lines: [
          l10n.clockedInAt(formatClock(context, attendance.clockInAt)),
          formatElapsed(l10n, DateTime.now().difference(attendance.clockInAt)),
        ],
        button: buttons,
      );
    }

    return _AttendanceView(
      key: const ValueKey('attendance-done'),
      title: l10n.attendanceDoneTitle,
      lines: [
        l10n.clockedInAt(formatClock(context, attendance.clockInAt)),
        l10n.clockedOutAt(formatClock(context, clockOutAt)),
        formatElapsed(l10n, clockOutAt.difference(attendance.clockInAt)),
      ],
      button: buttons,
    );
  }
}

class _AttendanceView extends StatelessWidget {
  const _AttendanceView({
    super.key,
    required this.title,
    required this.lines,
    required this.button,
  });

  final String title;
  final List<String> lines;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        for (final line in lines) ...[
          const SizedBox(height: 6),
          Text(
            line,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
          ),
        ],
        const SizedBox(height: 40),
        button,
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final enabled = onPressed != null && !busy;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: onPressed == null ? AppColors.hint : color,
            shape: const CircleBorder(),
            elevation: enabled ? 6 : 0,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              child: Center(
                child: busy
                    ? const SizedBox.square(
                        dimension: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 4,
                          color: AppColors.background,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(12),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 40, color: AppColors.background),
                              const SizedBox(height: 8),
                              Text(
                                label,
                                textAlign: TextAlign.center,
                                style: textTheme.titleLarge?.copyWith(
                                  color: AppColors.background,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
