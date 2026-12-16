import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../config/app_config.dart';

/// Accès singleton au client Supabase.
///
/// `SupabaseService.initialize` est appelé dans main() uniquement si les
/// clés sont configurées ; sinon l'app tourne en mode mock.
class SupabaseService {
  SupabaseService._();

  static SupabaseService? _instance;

  static bool get isReady => _instance != null;

  static SupabaseService get instance {
    final i = _instance;
    if (i == null) {
      throw StateError(
        'Supabase non initialisé — AppConfig.isSupabaseConfigured ?',
      );
    }
    return i;
  }

  static Future<void> initialize() async {
    if (!AppConfig.isSupabaseConfigured) return;
    await sb.Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey.isNotEmpty
          ? AppConfig.supabasePublishableKey
          : null,
      anonKey: AppConfig.supabaseAnonKey.isNotEmpty
          ? AppConfig.supabaseAnonKey
          : null,
      authOptions: const sb.FlutterAuthClientOptions(
        authFlowType: sb.AuthFlowType.pkce,
      ),
    );
    _instance = SupabaseService._();
  }

  sb.SupabaseClient get client => sb.Supabase.instance.client;

  /// Raccourcis pratiques
  sb.SupabaseQueryBuilder from(String table) => client.from(table);
  sb.SupabaseStorageClient get storage => client.storage;
  sb.GoTrueClient get auth => client.auth;
  sb.RealtimeChannel channel(String name) => client.channel(name);
}
