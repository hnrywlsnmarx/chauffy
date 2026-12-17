import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/action_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/leave.dart';
import '../../data/url_opener.dart';
import '../../data/repositories/leave_repository.dart';
import '../../l10n/app_localizations.dart';
import '../attendance_summary/attendance_summary_providers.dart';
import 'leave_providers.dart';
import 'leave_request_form.dart';
import 'leave_rules.dart';

class MyLeaveList extends ConsumerStatefulWidget {
  const MyLeaveList({super.key});

  @override
  ConsumerState<MyLeaveList> createState() => _MyLeaveListState();
}

class _MyLeaveListState extends ConsumerState<MyLeaveList> {
  String? _cancelling;

  Future<void> _cancel(LeaveRequest leave) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CancelDialog(),
    );
    if (reason == null || !mounted) {
      return;
    }
    setState(() => _cancelling = leave.id);
    try {
      await ref
          .read(leaveRepositoryProvider)
          .cancel(leave.id, reason: reason.isEmpty ? null : reason);
      messenger.showSnackBar(SnackBar(content: Text(l10n.leaveCancelDone)));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(classifyActionError(error).message(l10n))),
      );
    } finally {
      ref
        ..invalidate(myLeaveProvider)
        ..invalidate(attendanceSummaryProvider);
      if (mounted) {
        setState(() => _cancelling = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leaves = ref.watch(myLeaveProvider);
    final calendar = switch (leaves.value) {
      final list? when list.isNotEmpty =>
        ref.watch(leaveCalendarProvider(leaveRangeOf(list))).value,
      _ => null,
    };
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myLeaveProvider);
        try {
          await ref.read(myLeaveProvider.future);
        } on Exception {
          return;
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: switch (leaves) {
          AsyncValue(:final value?) when value.isEmpty => [
            _Empty(text: l10n.myLeaveEmpty),
          ],
          AsyncValue(:final value?) => [
            for (final leave in value) ...[
              _LeaveCard(
                leave: leave,
                workingDays: calendar?.workingDays(
                  leave.startDate,
                  leave.endDate,
                ),
                busy: _cancelling == leave.id,
                onCancel: _cancelling == null && leave.driverCanCancel
                    ? () => _cancel(leave)
                    : null,
              ),
              const SizedBox(height: 12),
            ],
          ],
          AsyncValue(hasError: true) => [
            _Empty(text: l10n.loadFailed),
            Center(
              child: OutlinedButton(
                onPressed: () => ref.invalidate(myLeaveProvider),
                child: Text(l10n.retry),
              ),
            ),
          ],
          _ => const [
            Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        },
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({
    required this.leave,
    required this.workingDays,
    required this.busy,
    required this.onCancel,
  });

  final LeaveRequest leave;
  final int? workingDays;
  final bool busy;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final period = leave.dayCount == 1
        ? formatLeaveDate(context, leave.startDate)
        : '${formatLeaveDate(context, leave.startDate)} - '
              '${formatLeaveDate(context, leave.endDate)}';
    final cancelledBy = leave.cancelledByDriver
        ? l10n.leaveCancelledByYou
        : l10n.leaveCancelledBy(leave.cancelledByName ?? '-');
    final cancelReason = leave.cancelReason?.trim();

    return Container(
      key: ValueKey('leave-item-${leave.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: leave.isActive ? AppColors.background : AppColors.field,
        border: Border.all(color: AppColors.field, width: 1.5),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  leave.typeName(language),
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _StatusChip(active: leave.isActive),
            ],
          ),
          const SizedBox(height: 4),
          Text(period, style: textTheme.bodyMedium),
          if (workingDays case final days?)
            Text(
              l10n.leaveDayCount(days),
              key: ValueKey('leave-days-${leave.id}'),
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          if (leave.reason case final reason? when reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l10n.leaveReasonLine(reason), style: textTheme.bodyMedium),
          ],
          if (leave.hasAttachment) ...[
            const SizedBox(height: 8),
            _AttachmentRow(leave: leave),
          ],
          if (!leave.isActive) ...[
            const SizedBox(height: 8),
            Text(
              cancelledBy,
              key: ValueKey('leave-cancelled-by-${leave.id}'),
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            if (cancelReason != null && cancelReason.isNotEmpty)
              Text(
                l10n.leaveReasonLine(cancelReason),
                style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
              ),
          ],
          if (leave.isActive) ...[
            const SizedBox(height: 12),
            if (leave.driverCanCancel)
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  key: ValueKey('leave-cancel-${leave.id}'),
                  onPressed: onCancel,
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.close),
                  label: Text(l10n.leaveCancelButton),
                ),
              )
            else
              Text(
                l10n.leaveCancelLocked,
                key: ValueKey('leave-locked-${leave.id}'),
                style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
              ),
          ],
        ],
      ),
    );
  }
}

class _AttachmentRow extends ConsumerWidget {
  const _AttachmentRow({required this.leave});

  final LeaveRequest leave;

  Future<void> _openDocument(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      final url = await ref
          .read(leaveRepositoryProvider)
          .attachmentUrl(leave.attachmentPath!);
      opened = await ref.read(urlOpenerProvider)(Uri.parse(url));
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.leaveAttachmentOpenFailed)),
      );
    }
  }

  Future<void> _preview(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final String url;
    try {
      url = await ref
          .read(leaveRepositoryProvider)
          .attachmentUrl(leave.attachmentPath!);
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.leaveAttachmentOpenFailed)),
      );
      return;
    }
    if (!context.mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const Padding(
                        padding: EdgeInsets.all(48),
                        child: CircularProgressIndicator(),
                      ),
                errorBuilder: (context, error, stackTrace) => Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(l10n.leaveAttachmentOpenFailed),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final image = leave.attachmentIsImage;
    return InkWell(
      key: ValueKey('leave-attachment-${leave.id}'),
      onTap: image
          ? () => _preview(context, ref)
          : () => _openDocument(context, ref),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: const BoxDecoration(
          color: AppColors.field,
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Row(
          children: [
            Icon(
              image ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
              size: 20,
              color: AppColors.muted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                leave.attachmentName ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ),
            Icon(
              image ? Icons.visibility_outlined : Icons.open_in_new,
              size: 18,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.hint,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Text(
        active ? l10n.leaveStatusActive : l10n.leaveStatusCancelled,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.background,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.leaveCancelTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.leaveCancelBody),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('leave-cancel-reason'),
            controller: _reason,
            maxLength: maxLeaveReasonLength,
            decoration: InputDecoration(labelText: l10n.leaveCancelReasonLabel),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.leaveKeep),
        ),
        FilledButton(
          key: const ValueKey('confirm-cancel-leave'),
          onPressed: () => Navigator.of(context).pop(_reason.text.trim()),
          child: Text(l10n.leaveCancelButton),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
      ),
    );
  }
}
