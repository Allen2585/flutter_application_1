class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = 'https://dyhzipomannaolklvkyi.supabase.co';

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_EfhV09O4JcRc_5sL9b97OA_FlI0y16v',
  );

  static bool get isConfigured =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      !anonKey.startsWith('PASTE_YOUR_');
}
