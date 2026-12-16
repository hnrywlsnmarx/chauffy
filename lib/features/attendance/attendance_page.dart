import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/action_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../core/utils/uuid.dart';
import '../../data/models/attendance.dart';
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
          ref.invalidate(todayAttendanceProvider);
          try {
            await ref.read(todayAttendanceProvider.future);
          } on Exception {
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

  Future<void> _clockIn() => _record((repository, l10n) async {
    final id = _pendingId ??= generateUuidV4();
    final saved = await repository.clockIn(
      attendanceId: id,
      deviceAt: DateTime.now(),
    );
    _pendingId = null;
    return (at: saved.clockInAt, message: l10n.clockInRecorded);
  });

  Future<void> _clockOut(Attendance attendance) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clockOutConfirmTitle),
        content: Text(l10n.clockOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-clock-out'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmYes),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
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
      }
      if (failure == ActionFailure.featureDisabled) {
        ref.invalidate(appFeaturesProvider);
      }
      messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    } finally {
      ref.invalidate(todayAttendanceProvider);
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayAttendanceProvider);

    if (today.hasError && !today.hasValue) {
      return _AttendanceView(
        title: l10n.loadFailed,
        lines: const [],
        button: OutlinedButton(
          onPressed: () => ref.invalidate(todayAttendanceProvider),
          child: Text(l10n.retry),
        ),
      );
    }
    if (!today.hasValue) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final attendance = today.value;
    if (attendance == null) {
      return _AttendanceView(
        key: const ValueKey('attendance-ready'),
        title: l10n.attendanceReadyTitle,
        lines: [l10n.attendanceReadyBody],
        button: _RoundButton(
          key: const ValueKey('clock-in'),
          label: l10n.clockInButton,
          icon: Icons.login,
          color: AppColors.primary,
          busy: _saving,
          onPressed: _clockIn,
        ),
      );
    }

    final clockOutAt = attendance.clockOutAt;
    if (clockOutAt == null) {
      return _AttendanceView(
        key: const ValueKey('attendance-open'),
        title: l10n.attendanceOpenTitle,
        lines: [
          l10n.clockedInAt(formatClock(context, attendance.clockInAt)),
          formatElapsed(l10n, DateTime.now().difference(attendance.clockInAt)),
        ],
        button: _RoundButton(
          key: const ValueKey('clock-out'),
          label: l10n.clockOutButton,
          icon: Icons.logout,
          color: const Color(0xFFB3261E),
          busy: _saving,
          onPressed: () => _clockOut(attendance),
        ),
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
      button: _RoundButton(
        key: const ValueKey('attendance-done-button'),
        label: l10n.attendanceDoneLabel,
        icon: Icons.check,
        color: AppColors.hint,
        busy: false,
        onPressed: null,
      ),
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
        Center(child: button),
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
    return SizedBox.square(
      dimension: 220,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: enabled ? 6 : 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: Center(
            child: busy
                ? const SizedBox.square(
                    dimension: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      color: AppColors.background,
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 48, color: AppColors.background),
                      const SizedBox(height: 12),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          color: AppColors.background,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
