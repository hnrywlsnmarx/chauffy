import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/utils/date_only.dart';
import '../models/attendance_day.dart';
import '../models/work_calendar.dart';
import '../supabase_client_provider.dart';

class CalendarRepository {
  CalendarRepository(this._client);

  final SupabaseClient _client;

  Future<WorkCalendar> fetchCalendar(DateTime from, DateTime to) async {
    final (policies, activations, holidays) = await (
      _client.from('work_policies').select('id, weekend_days'),
      _client
          .from('work_policy_activations')
          .select('policy_id, active_from')
          .order('active_from', ascending: false)
          .order('activated_at', ascending: false),
      _client
          .from('public_holidays')
          .select('holiday_date, kind')
          .gte('holiday_date', formatIsoDate(from))
          .lte('holiday_date', formatIsoDate(to)),
    ).wait;

    final weekendByPolicy = {
      for (final row in policies)
        row['id'] as String: [
          for (final day in (row['weekend_days'] as List<dynamic>? ?? const []))
            (day as num).toInt(),
        ],
    };
    return WorkCalendar(
      holidays: {
        for (final row in holidays)
          parseDateOnly(row['holiday_date'] as String): ?HolidayKind.tryParse(
            row['kind'] as String?,
          ),
      },
      activations: [
        for (final row in activations)
          PolicyActivation(
            activeFrom: parseDateOnly(row['active_from'] as String),
            weekendDays: weekendByPolicy[row['policy_id'] as String],
          ),
      ],
    );
  }
}

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepository(ref.watch(supabaseClientProvider));
});
