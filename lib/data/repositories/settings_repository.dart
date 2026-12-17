import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase_client_provider.dart';

class AppFeatures {
  const AppFeatures([this._enabled = const {}]);

  final Map<String, bool> _enabled;

  bool isEnabled(String key) => _enabled[key] ?? true;

  bool get arrival => isEnabled('arrival');
  bool get attendance => isEnabled('attendance');
  bool get pickupRequest => isEnabled('pickup_request');
  bool get tripLog => isEnabled('trip_log');
  bool get attendanceSummary => isEnabled('attendance_summary');
  bool get leave => isEnabled('leave');
}

class SettingsRepository {
  SettingsRepository(this._client);

  final SupabaseClient _client;

  Future<AppFeatures> fetchFeatures() async {
    final rows = await _client
        .from('feature_settings')
        .select('feature_key, is_enabled');
    return AppFeatures({
      for (final row in rows)
        row['feature_key'] as String: row['is_enabled'] as bool? ?? true,
    });
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(supabaseClientProvider));
});

final appFeaturesProvider = FutureProvider.autoDispose<AppFeatures>((ref) {
  return ref.watch(settingsRepositoryProvider).fetchFeatures();
});
