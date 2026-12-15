import 'package:chauffy/features/auth/auth_error_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('authErrorMessage', () {
    test('network failure', () {
      expect(
        authErrorMessage(AuthRetryableFetchException()),
        contains('koneksi internet'),
      );
    });

    test('invalid credentials by code', () {
      expect(
        authErrorMessage(
          const AuthApiException(
            'Invalid login credentials',
            statusCode: '400',
            code: 'invalid_credentials',
          ),
        ),
        'Email atau password salah.',
      );
    });

    test('invalid credentials by status fallback', () {
      expect(
        authErrorMessage(
          const AuthApiException('Bad request', statusCode: '400'),
        ),
        'Email atau password salah.',
      );
    });

    test('email not confirmed', () {
      expect(
        authErrorMessage(
          const AuthApiException(
            'x',
            statusCode: '400',
            code: 'email_not_confirmed',
          ),
        ),
        contains('belum dikonfirmasi'),
      );
    });

    test('banned user', () {
      expect(
        authErrorMessage(
          const AuthApiException('x', statusCode: '400', code: 'user_banned'),
        ),
        contains('diblokir'),
      );
    });

    test('rate limit by code and status', () {
      expect(
        authErrorMessage(
          const AuthApiException('x', code: 'over_request_rate_limit'),
        ),
        contains('Terlalu banyak'),
      );
      expect(
        authErrorMessage(const AuthApiException('x', statusCode: '429')),
        contains('Terlalu banyak'),
      );
    });

    test('unknown error', () {
      expect(
        authErrorMessage(Exception('boom')),
        contains('Terjadi kesalahan'),
      );
      expect(
        authErrorMessage(const AuthApiException('x', statusCode: '500')),
        contains('Terjadi kesalahan'),
      );
    });
  });
}
