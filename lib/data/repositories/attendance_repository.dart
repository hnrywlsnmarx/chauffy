import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/utils/date_only.dart';
import '../models/attendance.dart';
import '../models/attendance_day.dart';
import '../supabase_client_provider.dart';

class AttendanceRepository {
  AttendanceRepository(this._client);

  final SupabaseClient _client;

  Future<Attendance?> fetchToday(String driverId) async {
    final row = await _client
        .from('attendance_log')
        .select('id, clock_in_at, clock_out_at, is_today')
        .eq('driver_id', driverId)
        .eq('is_today', true)
        .limit(1)
        .maybeSingle();
    return row == null ? null : Attendance.fromJson(row);
  }

  Future<List<AttendanceDay>> fetchSummary(DateTime from, DateTime to) async {
    final rows = await _client.rpc<List<dynamic>>(
      'attendance_summary',
      params: {'p_from': formatIsoDate(from), 'p_to': formatIsoDate(to)},
    );
    return [
      for (final row in rows)
        AttendanceDay.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<DateTime?> fetchFirstWorkDate(String driverId, DateTime since) async {
    final row = await _client
        .from('attendance_log')
        .select('work_date')
        .eq('driver_id', driverId)
        .gte('work_date', formatIsoDate(since))
        .order('work_date')
        .limit(1)
        .maybeSingle();
    final value = row?['work_date'];
    return value is String ? parseDateOnly(value) : null;
  }

  Future<Attendance> clockIn({
    required String attendanceId,
    required DateTime deviceAt,
  }) => _call('clock_in', attendanceId, deviceAt);

  Future<Attendance> clockOut({
    required String attendanceId,
    required DateTime deviceAt,
  }) => _call('clock_out', attendanceId, deviceAt);

  Future<Attendance> _call(
    String function,
    String attendanceId,
    DateTime deviceAt,
  ) async {
    final row = await _client.rpc<Map<String, dynamic>>(
      function,
      params: {
        'p_attendance_id': attendanceId,
        'p_device_at': deviceAt.toUtc().toIso8601String(),
        'p_is_offline': false,
      },
    );
    return Attendance.fromJson(row);
  }
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.watch(supabaseClientProvider));
});
