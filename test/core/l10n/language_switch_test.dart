import 'package:chauffy/core/l10n/language_switch.dart';
import 'package:chauffy/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps languages to flag emoji', () {
    expect(languageFlag('en'), '🇬🇧');
    expect(languageFlag('id'), '🇮🇩');
    expect(languageFlag('it'), '🇮🇹');
  });

  test('unknown language has no flag', () {
    expect(languageFlag('xx'), isNull);
  });

  test('every supported language has a flag', () {
    for (final locale in AppLocalizations.supportedLocales) {
      expect(languageFlag(locale.languageCode), isNotNull, reason: '$locale');
    }
  });
}
