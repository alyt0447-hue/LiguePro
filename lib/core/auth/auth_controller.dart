import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/app_models.dart';
import '../models/user_role.dart';
import '../supabase/supabase_client.dart';

/// État de session LiguePro.
///
/// - Si Supabase est configuré : vraie auth (Google, Apple, téléphone+OTP)
///   et profil chargé depuis la table `profiles`.
/// - Sinon : mode mock (démo UI sans backend).
class AuthController extends ChangeNotifier {
  AppUser? _currentUser;
  UserRole? _pendingRole;
  sb.RealtimeChannel? _authChannel;

  AppUser? get currentUser => _currentUser;
  UserRole? get pendingRole => _pendingRole;
  bool get isLoggedIn => _currentUser != null;

  /// L'utilisateur a choisi son rôle mais n'a pas encore de compte.
  bool get needsOnboarding => !isLoggedIn && _pendingRole != null;

  bool get useSupabase => SupabaseService.isReady;

  /// À appeler une fois au démarrage (main).
  void init() {
    if (!useSupabase) return;
    // Écoute les changements d'état auth Supabase
    SupabaseService.instance.auth.onAuthStateChange.listen((state) {
      if (state.event == sb.AuthChangeEvent.signedIn ||
          state.event == sb.AuthChangeEvent.tokenRefreshed ||
          state.event == sb.AuthChangeEvent.userUpdated) {
        _loadProfile(state.session?.user);
      } else if (state.event == sb.AuthChangeEvent.signedOut) {
        _currentUser = null;
        notifyListeners();
      }
    });
    // Session déjà active (persistée)
    final session = SupabaseService.instance.auth.currentSession;
    if (session != null) _loadProfile(session.user);
  }

  Future<void> _loadProfile(sb.User? user) async {
    if (user == null) return;
    try {
      final row = await SupabaseService.instance.from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      _currentUser = _toAppUser(user, row);
    } catch (_) {
      _currentUser = _toAppUser(user, null);
    }
    notifyListeners();
  }

  AppUser _toAppUser(sb.User user, Map<String, dynamic>? profile) {
    final meta = user.userMetadata ?? {};
    return AppUser(
      id: user.id,
      username: (profile?['username'] ?? meta['username'] ?? 'joueur') as String,
      displayName:
          (profile?['display_name'] ?? meta['display_name'] ?? 'Joueur') as String,
      role: _parseRole(profile?['role'] ?? meta['role']),
      avatarUrl: (profile?['avatar_url'] ?? meta['avatar_url']) as String?,
      isSubscribed: profile?['subscription_status'] == 'active',
      subscriptionPlan: profile?['subscription_plan'] as String?,
    );
  }

  UserRole _parseRole(dynamic value) {
    if (value == null) return UserRole.supporter;
    return switch (value.toString()) {
      'joueur' => UserRole.joueur,
      'recruteur' => UserRole.recruteur,
      'club' => UserRole.club,
      'super_admin' => UserRole.superAdmin,
      _ => UserRole.supporter,
    };
  }

  void selectRole(UserRole role) {
    _pendingRole = role;
    notifyListeners();
  }

  /// Applique le rôle choisi à la création du compte (table profiles).
  Future<void> applyPendingRole() async {
    if (!useSupabase || _pendingRole == null || _currentUser == null) {
      _pendingRole = null;
      return;
    }
    final roleName = switch (_pendingRole!) {
      UserRole.joueur => 'joueur',
      UserRole.recruteur => 'recruteur',
      UserRole.club => 'club',
      UserRole.supporter => 'supporter',
      UserRole.superAdmin => 'super_admin',
    };
    await SupabaseService.instance
        .from('profiles')
        .update({'role': roleName})
        .eq('id', _currentUser!.id);
    _pendingRole = null;
    await _loadProfile(SupabaseService.instance.auth.currentUser);
  }

  // ── Auth Supabase ──────────────────────────────────────────────────

  Future<void> signInWithGoogle() => _oauth(sb.OAuthProvider.google);

  Future<void> signInWithApple() => _oauth(sb.OAuthProvider.apple);

  Future<void> _oauth(sb.OAuthProvider provider) async {
    if (!useSupabase) {
      signInDemo();
      return;
    }
    try {
      // URL complète de l'app (base href incluse : /LiguePro/ sur Pages).
      final redirectUrl = Uri.base
          .replace(query: null, fragment: null)
          .toString();
      await SupabaseService.instance.auth.signInWithOAuth(
        provider,
        redirectTo: redirectUrl,
      );
    } catch (e) {
      debugPrint('OAuth error: $e');
      rethrow;
    }
  }

  /// Envoie le code OTP par SMS (nécessite un provider SMS configuré
  /// dans Supabase : Twilio, MessageBird, Vonage…).
  Future<void> sendPhoneOtp(String phone) async {
    if (!useSupabase) {
      signInDemo();
      return;
    }
    await SupabaseService.instance.auth.signInWithOtp(
      phone: phone,
      shouldCreateUser: true,
    );
  }

  Future<void> verifyPhoneOtp(String phone, String token) async {
    if (!useSupabase) {
      signInDemo();
      return;
    }
    await SupabaseService.instance.auth.verifyOTP(
      type: sb.OtpType.sms,
      phone: phone,
      token: token,
    );
  }

  // ── Email + mot de passe ──────────────────────────────────────────

  Future<void> signInWithEmail(String email, String password) async {
    if (!useSupabase) {
      signInDemo();
      return;
    }
    await SupabaseService.instance.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!useSupabase) {
      signInDemo();
      return;
    }
    await SupabaseService.instance.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );
  }

  // ── Mode démo (sans backend) ───────────────────────────────────────

  void signInDemo() {
    final role = _pendingRole ?? UserRole.supporter;
    _currentUser = AppUser(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      username: 'joueur.liguepro',
      displayName: 'Joueur LiguePro',
      role: role,
    );
    _pendingRole = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    if (useSupabase) {
      await SupabaseService.instance.auth.signOut();
    }
    _currentUser = null;
    _pendingRole = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authChannel?.unsubscribe();
    super.dispose();
  }
}
