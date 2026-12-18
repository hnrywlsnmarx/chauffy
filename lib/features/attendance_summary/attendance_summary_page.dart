import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_only.dart';
import '../../core/utils/time_format.dart';
import '../../data/models/attendance_day.dart';
import '../../core/preferences/ui_preferences.dart';
import '../../l10n/app_localizations.dart';
import '../auth/profile_menu.dart';
import 'attendance_summary_logic.dart';
import 'attendance_summary_providers.dart';

class AttendanceSummaryPage extends ConsumerStatefulWidget {
  const AttendanceSummaryPage({super.key, this.today});

  final DateTime? today;

  @override
  ConsumerState<AttendanceSummaryPage> createState() =>
      _AttendanceSummaryPageState();
}

class _AttendanceSummaryPageState extends ConsumerState<AttendanceSummaryPage> {
  late final DateTime _currentMonth = monthStart(widget.today ?? appToday());
  late DateTime _month = _currentMonth;
  SummaryFilter _filter = SummaryFilter.all;
  late bool _breakdownOpen =
      ref.read(uiPreferencesProvider).readBool(summaryBreakdownOpenKey) ??
      false;

  void _toggleBreakdown() {
    setState(() => _breakdownOpen = !_breakdownOpen);
    ref
        .read(uiPreferencesProvider)
        .writeBool(summaryBreakdownOpenKey, _breakdownOpen);
  }

  void _shiftMonth(int delta) {
    setState(() => _month = addMonths(_month, delta));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final summary = ref.watch(attendanceSummaryProvider(_month));
    final canGoNext = _month.isBefore(_currentMonth);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendanceSummaryTitle),
        actions: const [ProfileMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(attendanceSummaryProvider(_month));
          try {
            await ref.read(attendanceSummaryProvider(_month).future);
          } on Exception {
            return;
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('summary-prev-month'),
                  tooltip: l10n.summaryPreviousMonth,
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(locale).format(_month),
                    key: const ValueKey('summary-month'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('summary-next-month'),
                  tooltip: l10n.summaryNextMonth,
                  onPressed: canGoNext ? () => _shiftMonth(1) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...switch (summary) {
              AsyncValue(hasValue: true, :final value) => _content(
                context,
                l10n,
                value,
              ),
              AsyncValue(hasError: true) => [
                _Message(text: l10n.loadFailed),
                Center(
                  child: OutlinedButton(
                    onPressed: () =>
                        ref.invalidate(attendanceSummaryProvider(_month)),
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
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l10n,
    SummaryData? data,
  ) {
    final entries = data?.entries ?? const <SummaryEntry>[];
    final shown = filterSummaryEntries(entries, _filter);
    return [
      if (data != null) ...[
        InkWell(
          key: const ValueKey('summary-breakdown-toggle'),
          onTap: _toggleBreakdown,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.summaryBreakdownTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(
                  _breakdownOpen
                      ? l10n.summaryBreakdownHide
                      : l10n.summaryBreakdownShow,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Icon(_breakdownOpen ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
        if (_breakdownOpen)
          _Breakdown(
            breakdown: data.breakdown,
            note: DateFormat.yMMMM(
              Localizations.localeOf(context).toLanguageTag(),
            ).format(_month),
          ),
        const SizedBox(height: 8),
      ],
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final filter in SummaryFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  key: ValueKey('summary-filter-${filter.name}'),
                  label: Text(_filterLabel(l10n, filter)),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (shown.isEmpty)
        _Message(
          key: const ValueKey('summary-empty'),
          text: entries.isEmpty ? l10n.summaryEmpty : l10n.summaryEmptyFiltered,
        )
      else
        for (final entry in shown) ...[
          _EntryTile(entry: entry),
          const SizedBox(height: 10),
        ],
    ];
  }
}

String _filterLabel(AppLocalizations l10n, SummaryFilter filter) =>
    switch (filter) {
      SummaryFilter.all => l10n.summaryFilterAll,
      SummaryFilter.complete => l10n.summaryFilterComplete,
      SummaryFilter.incomplete => l10n.summaryFilterIncomplete,
    };

const _bucketDots = {
  DayBucket.regular: Color(0xFF94A3B8),
  DayBucket.saturday: Color(0xFF0EA5E9),
  DayBucket.sundayHoliday: Color(0xFFEF4444),
};

String _bucketLabel(AppLocalizations l10n, DayBucket bucket) =>
    switch (bucket) {
      DayBucket.regular => l10n.summaryBucketRegular,
      DayBucket.saturday => l10n.summaryBucketSaturday,
      DayBucket.sundayHoliday => l10n.summaryBucketSundayHoliday,
    };

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.breakdown, required this.note});

  final SummaryBreakdown breakdown;
  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    _Stat bucketStat(DayBucket bucket, String value) => _Stat(
      key: ValueKey(bucket.name),
      label: _bucketLabel(l10n, bucket),
      value: value,
      dots: [_bucketDots[bucket]!],
    );
    return Column(
      key: const ValueKey('summary-breakdown'),
      children: [
        _StatGroup(
          key: const ValueKey('summary-group-attendance'),
          title: l10n.summaryGroupAttendance,
          note: note,
          stats: [
            for (final bucket in DayBucket.values)
              bucketStat(bucket, '${breakdown.bucket(bucket).days}'),
          ],
        ),
        _StatGroup(
          key: const ValueKey('summary-group-hours'),
          title: l10n.summaryGroupHours,
          note: note,
          stats: [
            for (final bucket in DayBucket.values)
              bucketStat(
                bucket,
                formatHoursMinutes(breakdown.hoursSeconds(bucket)),
              ),
          ],
        ),
        _StatGroup(
          key: const ValueKey('summary-group-overtime'),
          title: l10n.summaryGroupOvertime,
          note: note,
          stats: [
            _Stat(
              key: const ValueKey('overtime-regular-saturday'),
              label: l10n.summaryOvertimeRegularSaturday,
              value: formatHoursMinutes(
                breakdown.bucket(DayBucket.regular).overtimeSeconds +
                    breakdown.bucket(DayBucket.saturday).overtimeSeconds,
              ),
              dots: [
                _bucketDots[DayBucket.regular]!,
                _bucketDots[DayBucket.saturday]!,
              ],
            ),
            bucketStat(
              DayBucket.sundayHoliday,
              formatHoursMinutes(
                breakdown.bucket(DayBucket.sundayHoliday).overtimeSeconds,
              ),
            ),
            _Stat(
              key: const ValueKey('overtime-total'),
              label: l10n.summaryOvertimeTotal,
              value: formatHoursMinutes(breakdown.overtimeSeconds),
            ),
          ],
        ),
        _StatGroup(
          key: const ValueKey('summary-group-overall'),
          title: l10n.summaryGroupOverall,
          note: note,
          stats: [
            _Stat(
              key: const ValueKey('overall-worked'),
              label: l10n.summaryWorkedWithOvertime,
              value: formatHoursMinutes(breakdown.workedSeconds),
            ),
          ],
        ),
        _StatGroup(
          key: const ValueKey('summary-group-leave'),
          title: l10n.summaryGroupLeaveResting,
          note: note,
          stats: [
            _Stat(
              key: const ValueKey('leave-days'),
              label: l10n.summaryLeave,
              value: '${breakdown.leaveDays}',
              hint: l10n.summaryLeaveNote,
            ),
            _Stat(
              key: const ValueKey('resting-days'),
              label: l10n.summaryResting,
              value: '${breakdown.restingDays}',
              hint: l10n.summaryRestingNote,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatGroup extends StatelessWidget {
  const _StatGroup({
    super.key,
    required this.title,
    required this.note,
    required this.stats,
  });

  final String title;
  final String note;
  final List<_Stat> stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.field, width: 1.5),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                note,
                style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: stats[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.label,
    required this.value,
    this.dots = const [],
    this.hint,
  });

  final String label;
  final String value;
  final List<Color> dots;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final dotColor in dots)
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(top: 4, right: 5),
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (hint case final text?) ...[
            const SizedBox(height: 4),
            Text(
              text,
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final SummaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    final attendance = entry.attendance;
    final leave = entry.leave;
    final tags = <String>[
      if (attendance?.holidayName case final name? when name.isNotEmpty) name,
      if (attendance?.isWeekend ?? false) l10n.summaryWeekend,
      if (leave != null)
        l10n.summaryOnLeave(leave.typeName(locale.languageCode)),
      if (attendance?.isOffline ?? false) l10n.summaryOffline,
    ];
    final details = <String>[
      if (attendance != null) ...[
        _clockRange(context, l10n, attendance),
        if (attendance.workedSeconds case final worked?)
          l10n.summaryWorked(formatHoursMinutes(worked)),
        if (attendance.hasOvertime)
          l10n.summaryOvertime(
            formatHoursMinutes(attendance.overtimeSeconds ?? 0),
          ),
      ],
    ];

    return Container(
      key: ValueKey('summary-entry-${formatIsoDate(entry.date)}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: leave != null && attendance == null
            ? AppColors.attention
            : AppColors.background,
        border: Border.all(color: AppColors.field, width: 1.5),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat.yMMMEd(locale.toLanguageTag()).format(entry.date),
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final line in details) ...[
            const SizedBox(height: 4),
            Text(line, style: textTheme.bodyMedium),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final tag in tags) _Tag(text: tag)],
            ),
          ],
        ],
      ),
    );
  }

  String _clockRange(
    BuildContext context,
    AppLocalizations l10n,
    AttendanceDay attendance,
  ) {
    final clockIn = formatClock(context, attendance.clockInAt);
    final clockOut = attendance.clockOutAt;
    if (clockOut != null) {
      return '$clockIn - ${formatClock(context, clockOut)}';
    }
    final state = attendance.state == AttendanceDayState.incomplete
        ? l10n.summaryStateIncomplete
        : l10n.summaryStateOpen;
    return '$clockIn - $state';
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: const BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.text});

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
