import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/location_fix.dart';
import '../models/shift.dart';
import '../supabase_client_provider.dart';

const _shiftColumns = 'id, driver_id, start_at, end_at, flagged_incomplete_at';

class ShiftRepository {
  ShiftRepository(this._client);

  final SupabaseClient _client;

  Future<Shift?> fetchOpenShift(String driverId) async {
    final row = await _client
        .from('shifts')
        .select(_shiftColumns)
        .eq('driver_id', driverId)
        .isFilter('end_at', null)
        .isFilter('flagged_incomplete_at', null)
        .order('start_at')
        .limit(1)
        .maybeSingle();
    return row == null ? null : Shift.fromJson(row);
  }

  Future<Shift> startShift({
    required String shiftId,
    required DateTime deviceAt,
    required LocationFix location,
  }) => _call('start_shift', shiftId, deviceAt, location);

  Future<Shift> endShift({
    required String shiftId,
    required DateTime deviceAt,
    required LocationFix location,
  }) => _call('end_shift', shiftId, deviceAt, location);

  Future<Shift> _call(
    String function,
    String shiftId,
    DateTime deviceAt,
    LocationFix location,
  ) async {
    final row = await _client.rpc<Map<String, dynamic>>(
      function,
      params: {
        'p_shift_id': shiftId,
        'p_device_at': deviceAt.toUtc().toIso8601String(),
        'p_is_offline': false,
        ...location.toRpcParams(),
      },
    );
    return Shift.fromJson(row);
  }
}

final shiftRepositoryProvider = Provider<ShiftRepository>((ref) {
  return ShiftRepository(ref.watch(supabaseClientProvider));
});
