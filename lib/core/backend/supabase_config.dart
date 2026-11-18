class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String _publishableKeyEnv = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: '',
  );

  static const String _legacyAnonKeyEnv = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static String get publishableKey => _publishableKeyEnv.trim().isNotEmpty
      ? _publishableKeyEnv.trim()
      : _legacyAnonKeyEnv.trim();

  static bool get isConfigured =>
      url.trim().isNotEmpty && publishableKey.isNotEmpty;
}