abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static void ensureValid() {
    final problems = validate(url: supabaseUrl, key: supabaseKey);
    if (problems.isNotEmpty) {
      throw StateError(
        'Invalid env: ${problems.join('; ')}. '
        'Run with --dart-define-from-file=env.json',
      );
    }
  }

  static List<String> validate({required String url, required String key}) {
    final uri = Uri.tryParse(url.trim());
    return [
      if (url.trim().isEmpty)
        'SUPABASE_URL is missing'
      else if (uri == null || uri.scheme != 'https' || uri.host.isEmpty)
        'SUPABASE_URL must be a valid https URL',
      if (key.trim().isEmpty)
        'SUPABASE_ANON_KEY is missing'
      else if (key.trim().startsWith('sb_secret_'))
        'SUPABASE_ANON_KEY must not be a secret key',
    ];
  }
}
