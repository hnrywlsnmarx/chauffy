import 'package:chauffy/core/l10n/locale_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderContainer _container(LocaleStore store) {
  final container = ProviderContainer(
    overrides: [localeStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('resolveLocale', () {
    test('defaults to English', () {
      expect(resolveLocale(null), const Locale('en'));
      expect(resolveLocale('fr'), const Locale('en'));
    });

    test('accepts supported languages', () {
      expect(resolveLocale('en'), const Locale('en'));
      expect(resolveLocale('id'), const Locale('id'));
      expect(resolveLocale('it'), const Locale('it'));
    });
  });

  group('LocaleController', () {
    test('starts in English when nothing is stored', () {
      final container = _container(MemoryLocaleStore());
      expect(container.read(localeControllerProvider), const Locale('en'));
    });

    test('restores the stored language', () {
      final container = _container(MemoryLocaleStore('id'));
      expect(container.read(localeControllerProvider), const Locale('id'));
    });

    test('ignores an unsupported stored language', () {
      final container = _container(MemoryLocaleStore('fr'));
      expect(container.read(localeControllerProvider), const Locale('en'));
    });

    test('select switches and persists the language', () async {
      final store = MemoryLocaleStore();
      final container = _container(store);

      await container
          .read(localeControllerProvider.notifier)
          .select(const Locale('id'));

      expect(container.read(localeControllerProvider), const Locale('id'));
      expect(store.read(), 'id');
    });

    test('select falls back to English for unsupported languages', () async {
      final store = MemoryLocaleStore('id');
      final container = _container(store);

      await container
          .read(localeControllerProvider.notifier)
          .select(const Locale('fr'));

      expect(container.read(localeControllerProvider), const Locale('en'));
      expect(store.read(), 'en');
    });
  });
}
