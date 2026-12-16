/// Configuration runtime — valeurs injectées via --dart-define.
///
/// Ne jamais commiter les vraies clés. Exemple :
/// flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///             --dart-define=SUPABASE_ANON_KEY=eyJ...
class AppConfig {
  AppConfig._();

  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  static const String fedapayPublicKey =
      String.fromEnvironment('FEDAPAY_PUBLIC_KEY', defaultValue: '');
  static const String fedapaySecretKey =
      String.fromEnvironment('FEDAPAY_SECRET_KEY', defaultValue: '');

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
