class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://evhwieywttyytzbqzcth.supabase.co',
  );
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable__swKZa4oB52O1RvgllVETg_TJsenlRq',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
