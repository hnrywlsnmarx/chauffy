import 'dart:convert';
import 'dart:io';

import 'package:chauffy/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String languageCode) =>
    jsonDecode(File('lib/l10n/app_$languageCode.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

Set<String> _placeholders(String message) =>
    RegExp(r'\{(\w+)\}').allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  final english = _arb('en');
  final arbCodes = Directory('lib/l10n')
      .listSync()
      .map((entry) => entry.uri.pathSegments.last)
      .map((name) => RegExp(r'^app_(\w+)\.arb$').firstMatch(name)?.group(1))
      .whereType<String>()
      .toSet();

  test('every ARB file is a supported locale', () {
    expect(
      arbCodes,
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
    );
  });

  for (final code in arbCodes.difference({'en'})) {
    group('app_$code.arb', () {
      final translated = _arb(code);

      test('has exactly the English keys', () {
        expect(_messageKeys(translated), _messageKeys(english));
      });

      test('is not empty and keeps placeholders', () {
        for (final key in _messageKeys(english)) {
          final source = english[key] as String;
          final message = translated[key] as String;
          expect(message.trim(), isNotEmpty, reason: key);
          expect(_placeholders(message), _placeholders(source), reason: key);
        }
      });
    });
  }
}
