import 'package:supabase_flutter/supabase_flutter.dart';

const _networkMessage =
    'Tidak dapat terhubung ke server. Periksa koneksi internet lalu coba lagi.';
const _invalidCredentialsMessage = 'Email atau password salah.';
const _rateLimitMessage =
    'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
const _genericMessage = 'Terjadi kesalahan. Coba lagi beberapa saat lagi.';

String authErrorMessage(Object error) {
  if (error is AuthRetryableFetchException) {
    return _networkMessage;
  }
  if (error is AuthException) {
    switch (error.code) {
      case 'invalid_credentials':
        return _invalidCredentialsMessage;
      case 'email_not_confirmed':
        return 'Email belum dikonfirmasi. Hubungi admin.';
      case 'user_banned':
        return 'Akun diblokir. Hubungi admin.';
      case 'over_request_rate_limit':
        return _rateLimitMessage;
    }
    switch (error.statusCode) {
      case '400':
        return _invalidCredentialsMessage;
      case '429':
        return _rateLimitMessage;
    }
  }
  return _genericMessage;
}
