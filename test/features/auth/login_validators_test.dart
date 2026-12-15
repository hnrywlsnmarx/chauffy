import 'package:chauffy/features/auth/login_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateEmail', () {
    test('requires a value', () {
      expect(validateEmail(null), 'Email wajib diisi.');
      expect(validateEmail('   '), 'Email wajib diisi.');
    });

    test('rejects invalid format', () {
      expect(validateEmail('supir'), 'Format email tidak valid.');
      expect(validateEmail('supir@'), 'Format email tidak valid.');
      expect(validateEmail('supir@mail'), 'Format email tidak valid.');
      expect(validateEmail('su pir@mail.com'), 'Format email tidak valid.');
    });

    test('accepts valid email with surrounding spaces', () {
      expect(validateEmail(' supir+test@mail.com '), isNull);
    });
  });

  group('validatePassword', () {
    test('requires a value', () {
      expect(validatePassword(null), 'Password wajib diisi.');
      expect(validatePassword(''), 'Password wajib diisi.');
    });

    test('accepts any non-empty value', () {
      expect(validatePassword(' '), isNull);
      expect(validatePassword('rahasia'), isNull);
    });
  });
}
