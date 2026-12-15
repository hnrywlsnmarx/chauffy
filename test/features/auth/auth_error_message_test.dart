import 'package:chauffy/features/auth/auth_error_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/localized_app.dart';

void main() {
  group('classifyAuthError', () {
    test('network failure', () {
      expect(
        classifyAuthError(AuthRetryableFetchException()),
        AuthFailure.network,
      );
    });

    test('invalid credentials by code', () {
      expect(
        classifyAuthError(
          const AuthApiException(
            'Invalid login credentials',
            statusCode: '400',
            code: 'invalid_credentials',
          ),
        ),
        AuthFailure.invalidCredentials,
      );
    });

    test('invalid credentials by status fallback', () {
      expect(
        classifyAuthError(
          const AuthApiException('Bad request', statusCode: '400'),
        ),
        AuthFailure.invalidCredentials,
      );
    });

    test('email not confirmed', () {
      expect(
        classifyAuthError(
          const AuthApiException(
            'x',
            statusCode: '400',
            code: 'email_not_confirmed',
          ),
        ),
        AuthFailure.emailNotConfirmed,
      );
    });

    test('banned user', () {
      expect(
        classifyAuthError(
          const AuthApiException('x', statusCode: '400', code: 'user_banned'),
        ),
        AuthFailure.userBanned,
      );
    });

    test('rate limit by code and status', () {
      expect(
        classifyAuthError(
          const AuthApiException('x', code: 'over_request_rate_limit'),
        ),
        AuthFailure.rateLimited,
      );
      expect(
        classifyAuthError(const AuthApiException('x', statusCode: '429')),
        AuthFailure.rateLimited,
      );
    });

    test('unknown error', () {
      expect(classifyAuthError(Exception('boom')), AuthFailure.unknown);
      expect(
        classifyAuthError(const AuthApiException('x', statusCode: '500')),
        AuthFailure.unknown,
      );
    });
  });

  group('AuthFailure.message', () {
    test('uses the active language', () {
      expect(
        AuthFailure.invalidCredentials.message(en),
        'Incorrect email or password.',
      );
      expect(
        AuthFailure.invalidCredentials.message(id),
        'Email atau kata sandi salah.',
      );
    });

    test('every failure has a distinct message in each language', () {
      for (final l10n in [en, id]) {
        final messages = AuthFailure.values.map((f) => f.message(l10n));
        expect(messages.every((m) => m.isNotEmpty), isTrue);
        expect(messages.toSet(), hasLength(AuthFailure.values.length));
      }
    });
  });
}
