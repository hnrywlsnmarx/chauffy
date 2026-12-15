import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

abstract interface class LocaleStore {
  String? read();
  Future<void> write(String languageCode);
}

class MemoryLocaleStore implements LocaleStore {
  MemoryLocaleStore([this._value]);

  String? _value;

  @override
  String? read() => _value;

  @override
  Future<void> write(String languageCode) async => _value = languageCode;
}

class PreferencesLocaleStore implements LocaleStore {
  PreferencesLocaleStore._(this._preferences);

  static const key = 'app_locale';

  final SharedPreferencesWithCache _preferences;

  static Future<PreferencesLocaleStore> create() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {key}),
    );
    return PreferencesLocaleStore._(preferences);
  }

  @override
  String? read() => _preferences.getString(key);

  @override
  Future<void> write(String languageCode) =>
      _preferences.setString(key, languageCode);
}

final localeStoreProvider = Provider<LocaleStore>((ref) => MemoryLocaleStore());

const defaultLocale = Locale('en');

Locale resolveLocale(String? languageCode) {
  for (final locale in AppLocalizations.supportedLocales) {
    if (locale.languageCode == languageCode) {
      return locale;
    }
  }
  return defaultLocale;
}

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => resolveLocale(ref.watch(localeStoreProvider).read());

  Future<void> select(Locale locale) async {
    final resolved = resolveLocale(locale.languageCode);
    if (resolved == state) {
      return;
    }
    state = resolved;
    await ref.read(localeStoreProvider).write(resolved.languageCode);
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);
