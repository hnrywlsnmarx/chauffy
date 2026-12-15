import 'package:chauffy/core/config/env.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Env.validate', () {
    test('accepts https url and publishable key', () {
      expect(
        Env.validate(
          url: 'https://abc.supabase.co',
          key: 'sb_publishable_xyz',
        ),
        isEmpty,
      );
    });

    test('reports missing values', () {
      expect(Env.validate(url: '', key: ' '), [
        'SUPABASE_URL is missing',
        'SUPABASE_ANON_KEY is missing',
      ]);
    });

    test('rejects non-https url', () {
      expect(
        Env.validate(url: 'http://abc.supabase.co', key: 'sb_publishable_x'),
        ['SUPABASE_URL must be a valid https URL'],
      );
    });

    test('rejects secret key', () {
      expect(
        Env.validate(url: 'https://abc.supabase.co', key: 'sb_secret_x'),
        ['SUPABASE_ANON_KEY must not be a secret key'],
      );
    });
  });
}
