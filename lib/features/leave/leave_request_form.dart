import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/action_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_only.dart';
import '../../core/utils/uuid.dart';
import '../../data/attachment_picker.dart';
import '../../data/models/leave.dart';
import '../../data/models/leave_attachment.dart';
import '../../data/repositories/leave_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../attendance_summary/attendance_summary_providers.dart';
import 'leave_providers.dart';
import 'leave_rules.dart';

String formatLeaveDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMEd(locale).format(date);
}

class LeaveRequestForm extends ConsumerStatefulWidget {
  const LeaveRequestForm({super.key, this.today, this.onSubmitted});

  final DateTime? today;
  final VoidCallback? onSubmitted;

  @override
  ConsumerState<LeaveRequestForm> createState() => _LeaveRequestFormState();
}

class _LeaveRequestFormState extends ConsumerState<LeaveRequestForm> {
  final _reason = TextEditingController();
  LeaveType? _type;
  DateTime? _start;
  DateTime? _end;
  LeaveAttachment? _attachment;
  String? _attachmentError;
  String? _pendingId;
  bool _submitted = false;
  bool _saving = false;
  int _formVersion = 0;

  DateTime get _today => widget.today ?? appToday();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _changed(VoidCallback update) {
    setState(() {
      update();
      _pendingId = null;
    });
  }

  void _selectType(LeaveType? type) {
    _changed(() {
      _type = type;
      final start = _start;
      if (type != null &&
          start != null &&
          !withinBounds(start, leaveStartBounds(type, _today))) {
        _start = null;
        _end = null;
      }
    });
  }

  Future<DateTime?> _pick(DateTime? current, DateBounds bounds) async {
    final initial = current != null && withinBounds(current, bounds)
        ? current
        : bounds.first;
    final picked = await showDatePicker(
      context: context,
      initialDate: _local(initial),
      firstDate: _local(bounds.first),
      lastDate: _local(bounds.last),
    );
    return picked == null ? null : dateOnly(picked);
  }

  Future<void> _pickStart() async {
    final type = _type;
    if (type == null) {
      return;
    }
    final picked = await _pick(_start, leaveStartBounds(type, _today));
    if (picked == null || !mounted) {
      return;
    }
    _changed(() {
      _start = picked;
      final end = _end;
      if (end == null || !withinBounds(end, leaveEndBounds(picked))) {
        _end = picked;
      }
    });
  }

  Future<void> _pickEnd() async {
    final start = _start;
    if (start == null) {
      return;
    }
    final picked = await _pick(_end, leaveEndBounds(start));
    if (picked == null || !mounted) {
      return;
    }
    _changed(() => _end = picked);
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    setState(() => _submitted = true);
    final type = _type;
    final start = _start;
    final end = _end;
    final reason = type?.reasonRequired == true ? _reason.text.trim() : '';
    final attachment = type?.attachmentRequired == true ? _attachment : null;
    final calendar = start == null || end == null
        ? null
        : ref.read(leaveCalendarProvider((from: start, to: end))).value;
    if (type == null ||
        start == null ||
        end == null ||
        calendar?.workingDays(start, end) == 0 ||
        (reason.isEmpty && type.reasonRequired) ||
        reason.length > maxLeaveReasonLength ||
        (attachment == null && type.attachmentRequired)) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final id = _pendingId ??= generateUuidV4();
      await ref
          .read(leaveRepositoryProvider)
          .requestLeave(
            requestId: id,
            leaveTypeId: type.id,
            startDate: start,
            endDate: end,
            reason: reason.isEmpty ? null : reason,
            attachment: attachment,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _pendingId = null;
        _submitted = false;
        _type = null;
        _start = null;
        _end = null;
        _attachment = null;
        _attachmentError = null;
        _reason.clear();
        _formVersion++;
      });
      ref
        ..invalidate(myLeaveProvider)
        ..invalidate(attendanceSummaryProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.leaveSubmitted)));
      widget.onSubmitted?.call();
    } catch (error) {
      final failure = classifyActionError(error);
      if (failure != ActionFailure.network) {
        _pendingId = null;
      }
      if (failure == ActionFailure.featureDisabled) {
        ref.invalidate(appFeaturesProvider);
      }
      if (failure == ActionFailure.leaveTypeUnavailable) {
        ref.invalidate(leaveTypesProvider);
      }
      messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _pickAttachment(
    Future<PickResult> Function(AttachmentPicker picker) pick,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final PickResult result;
    try {
      result = await pick(ref.read(attachmentPickerProvider));
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.leaveAttachmentPickFailed)),
      );
      return;
    }
    if (!mounted) {
      return;
    }
    switch (result) {
      case PickCancelled():
        return;
      case PickTooLarge():
        setState(() => _attachmentError = l10n.leaveAttachmentTooLarge);
      case PickUnsupported():
        setState(() => _attachmentError = l10n.leaveAttachmentUnsupported);
      case Picked(:final attachment):
        _changed(() {
          _attachment = attachment;
          _attachmentError = null;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final types = ref.watch(leaveTypesProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(leaveTypesProvider);
        try {
          await ref.read(leaveTypesProvider.future);
        } on Exception {
          return;
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: switch (types) {
          AsyncValue(:final value?) when value.isEmpty => [
            _Notice(
              key: const ValueKey('leave-no-types'),
              text: l10n.leaveNoTypes,
            ),
          ],
          AsyncValue(:final value?) => _fields(context, l10n, value),
          AsyncValue(hasError: true) => [
            _Notice(text: l10n.loadFailed),
            Center(
              child: OutlinedButton(
                onPressed: () => ref.invalidate(leaveTypesProvider),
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

  List<Widget> _fields(
    BuildContext context,
    AppLocalizations l10n,
    List<LeaveType> types,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    final selected = types.where((type) => type.id == _type?.id).firstOrNull;
    final reason = _reason.text.trim();
    final reasonRequired = selected?.reasonRequired ?? false;
    final attachmentRequired = selected?.attachmentRequired ?? false;
    final textTheme = Theme.of(context).textTheme;

    return [
      KeyedSubtree(
        key: ValueKey('leave-form-$_formVersion'),
        child: DropdownButtonFormField<String>(
          key: const ValueKey('leave-type-field'),
          initialValue: selected?.id,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.leaveTypeLabel,
            errorText: _submitted && selected == null
                ? l10n.leaveTypeRequired
                : null,
          ),
          items: [
            for (final type in types)
              DropdownMenuItem(
                key: ValueKey('leave-type-${type.code}'),
                value: type.id,
                child: Text(type.name(language)),
              ),
          ],
          onChanged: _saving
              ? null
              : (id) => _selectType(
                  types.where((type) => type.id == id).firstOrNull,
                ),
        ),
      ),
      if (selected != null) ...[
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.leaveEarliestStart(
              formatLeaveDate(context, selected.earliestStart(_today)),
            ),
            key: const ValueKey('leave-earliest-start'),
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ),
      ],
      const SizedBox(height: 16),
      _DateField(
        key: const ValueKey('leave-start-field'),
        label: l10n.leaveStartLabel,
        value: _start,
        errorText: _submitted && _start == null ? l10n.leaveDateRequired : null,
        onTap: selected == null || _saving ? null : _pickStart,
      ),
      const SizedBox(height: 16),
      _DateField(
        key: const ValueKey('leave-end-field'),
        label: l10n.leaveEndLabel,
        value: _end,
        errorText: _submitted && _end == null ? l10n.leaveDateRequired : null,
        onTap: _start == null || _saving ? null : _pickEnd,
      ),
      if (_start case final start?) ...[
        if (_end case final end?)
          if (ref.watch(leaveCalendarProvider((from: start, to: end))).value
              case final calendar?) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: switch (calendar.workingDays(start, end)) {
                0 => Text(
                  l10n.actionErrorLeaveNoWorkingDays,
                  key: const ValueKey('leave-no-working-days'),
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                final days => Text(
                  l10n.leaveDayCount(days),
                  key: const ValueKey('leave-day-count'),
                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              },
            ),
          ],
      ],
      if (reasonRequired) ...[
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('leave-reason-field'),
          controller: _reason,
          enabled: !_saving,
          minLines: 3,
          maxLines: 5,
          maxLength: maxLeaveReasonLength,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _changed(() {}),
          decoration: InputDecoration(
            labelText: l10n.leaveReasonLabel,
            hintText: l10n.leaveReasonHint,
            alignLabelWithHint: true,
            errorText: _submitted && reason.isEmpty
                ? l10n.leaveReasonRequired
                : null,
          ),
        ),
      ],
      if (attachmentRequired) ...[
        const SizedBox(height: 16),
        _AttachmentField(
          attachment: _attachment,
          errorText:
              _attachmentError ??
              (_submitted && _attachment == null
                  ? l10n.leaveAttachmentRequired
                  : null),
          enabled: !_saving,
          onCamera: () => _pickAttachment((picker) => picker.takePhoto()),
          onFile: () => _pickAttachment((picker) => picker.chooseFile()),
          onRemove: () => _changed(() {
            _attachment = null;
            _attachmentError = null;
          }),
        ),
      ],
      const SizedBox(height: 24),
      FilledButton(
        key: const ValueKey('leave-submit'),
        onPressed: _saving ? null : _submit,
        child: _saving
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.background,
                ),
              )
            : Text(l10n.leaveSubmit),
      ),
    ];
  }
}

DateTime _local(DateTime date) => DateTime(date.year, date.month, date.day);

String formatFileSize(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

class _AttachmentField extends StatelessWidget {
  const _AttachmentField({
    required this.attachment,
    required this.errorText,
    required this.enabled,
    required this.onCamera,
    required this.onFile,
    required this.onRemove,
  });

  final LeaveAttachment? attachment;
  final String? errorText;
  final bool enabled;
  final VoidCallback onCamera;
  final VoidCallback onFile;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final picked = attachment;
    final error = errorText;
    return Column(
      key: const ValueKey('leave-attachment-field'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.leaveAttachmentLabel, style: textTheme.titleSmall),
        const SizedBox(height: 2),
        Text(
          l10n.leaveAttachmentRequiredHint,
          style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 10),
        if (picked == null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('leave-attachment-camera'),
                onPressed: enabled ? onCamera : null,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.leaveAttachmentCamera),
              ),
              OutlinedButton.icon(
                key: const ValueKey('leave-attachment-file'),
                onPressed: enabled ? onFile : null,
                icon: const Icon(Icons.attach_file),
                label: Text(l10n.leaveAttachmentFile),
              ),
            ],
          )
        else
          Container(
            key: const ValueKey('leave-attachment-picked'),
            padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
            decoration: const BoxDecoration(
              color: AppColors.field,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: Row(
              children: [
                Icon(
                  picked.isImage
                      ? Icons.image_outlined
                      : Icons.picture_as_pdf_outlined,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        picked.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium,
                      ),
                      Text(
                        formatFileSize(picked.size),
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const ValueKey('leave-attachment-remove'),
                  tooltip: l10n.leaveAttachmentRemove,
                  onPressed: enabled ? onRemove : null,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error,
            key: const ValueKey('leave-attachment-error'),
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    super.key,
    required this.label,
    required this.value,
    required this.errorText,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final String? errorText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final date = value;
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: InputDecorator(
        isEmpty: date == null,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          enabled: onTap != null,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(date == null ? '' : formatLeaveDate(context, date)),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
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
