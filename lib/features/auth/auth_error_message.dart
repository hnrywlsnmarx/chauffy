import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';

enum AuthFailure {
  network,
  invalidCredentials,
  emailNotConfirmed,
  userBanned,
  rateLimited,
  unknown,
}

AuthFailure classifyAuthError(Object error) {
  if (error is AuthRetryableFetchException) {
    return AuthFailure.network;
  }
  if (error is AuthException) {
    switch (error.code) {
      case 'invalid_credentials':
        return AuthFailure.invalidCredentials;
      case 'email_not_confirmed':
        return AuthFailure.emailNotConfirmed;
      case 'user_banned':
        return AuthFailure.userBanned;
      case 'over_request_rate_limit':
        return AuthFailure.rateLimited;
    }
    switch (error.statusCode) {
      case '400':
        return AuthFailure.invalidCredentials;
      case '429':
        return AuthFailure.rateLimited;
    }
  }
  return AuthFailure.unknown;
}

extension AuthFailureMessage on AuthFailure {
  String message(AppLocalizations l10n) => switch (this) {
    AuthFailure.network => l10n.authErrorNetwork,
    AuthFailure.invalidCredentials => l10n.authErrorInvalidCredentials,
    AuthFailure.emailNotConfirmed => l10n.authErrorEmailNotConfirmed,
    AuthFailure.userBanned => l10n.authErrorUserBanned,
    AuthFailure.rateLimited => l10n.authErrorRateLimited,
    AuthFailure.unknown => l10n.authErrorUnknown,
  };
}
