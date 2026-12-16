/// Configuration runtime — valeurs injectées via --dart-define.
///
/// Ne jamais commiter les vraies clés. Exemple :
/// flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///             --dart-define=SUPABASE_ANON_KEY=eyJ...
class AppConfig {
  AppConfig._();

  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');

  /// Nouvelle clé publishable Supabase (format sb_publishable_...).
  /// L'ancienne anon key JWT (eyJ...) reste acceptée via SUPABASE_ANON_KEY.
  static const String supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY', defaultValue: '');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  static String get supabaseKey =>
      supabasePublishableKey.isNotEmpty ? supabasePublishableKey : supabaseAnonKey;

  static const String fedapayPublicKey =
      String.fromEnvironment('FEDAPAY_PUBLIC_KEY', defaultValue: '');
  static const String fedapaySecretKey =
      String.fromEnvironment('FEDAPAY_SECRET_KEY', defaultValue: '');

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
