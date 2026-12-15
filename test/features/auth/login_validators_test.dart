import 'package:chauffy/features/auth/login_validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_app.dart';

void main() {
  group('validateEmail', () {
    test('requires a value', () {
      expect(validateEmail(en, null), en.emailRequired);
      expect(validateEmail(en, '   '), en.emailRequired);
    });

    test('rejects invalid format', () {
      expect(validateEmail(en, 'supir'), en.emailInvalid);
      expect(validateEmail(en, 'supir@'), en.emailInvalid);
      expect(validateEmail(en, 'supir@mail'), en.emailInvalid);
      expect(validateEmail(en, 'su pir@mail.com'), en.emailInvalid);
    });

    test('accepts valid email with surrounding spaces', () {
      expect(validateEmail(en, ' supir+test@mail.com '), isNull);
    });

    test('follows the given language', () {
      expect(validateEmail(en, ''), 'Email is required.');
      expect(validateEmail(id, ''), 'Email wajib diisi.');
      expect(validateEmail(id, 'supir'), 'Format email tidak valid.');
    });
  });

  group('validatePassword', () {
    test('requires a value', () {
      expect(validatePassword(en, null), en.passwordRequired);
      expect(validatePassword(en, ''), en.passwordRequired);
    });

    test('accepts any non-empty value', () {
      expect(validatePassword(en, ' '), isNull);
      expect(validatePassword(en, 'rahasia'), isNull);
    });

    test('follows the given language', () {
      expect(validatePassword(en, ''), 'Password is required.');
      expect(validatePassword(id, ''), 'Kata sandi wajib diisi.');
    });
  });
}
