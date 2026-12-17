import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const summaryBreakdownOpenKey = 'summary_breakdown_open';

abstract interface class UiPreferences {
  bool? readBool(String key);
  Future<void> writeBool(String key, bool value);
}

class MemoryUiPreferences implements UiPreferences {
  MemoryUiPreferences([Map<String, bool>? values]) : _values = {...?values};

  final Map<String, bool> _values;

  @override
  bool? readBool(String key) => _values[key];

  @override
  Future<void> writeBool(String key, bool value) async => _values[key] = value;
}

class SharedUiPreferences implements UiPreferences {
  SharedUiPreferences._(this._preferences);

  final SharedPreferencesWithCache _preferences;

  static Future<SharedUiPreferences> create() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {summaryBreakdownOpenKey},
      ),
    );
    return SharedUiPreferences._(preferences);
  }

  @override
  bool? readBool(String key) => _preferences.getBool(key);

  @override
  Future<void> writeBool(String key, bool value) =>
      _preferences.setBool(key, value);
}

final uiPreferencesProvider = Provider<UiPreferences>(
  (ref) => MemoryUiPreferences(),
);
