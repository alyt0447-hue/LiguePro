import 'package:flutter/foundation.dart';

import '../models/app_models.dart';
import '../models/user_role.dart';

/// État de session minimal pour le prototype.
/// Sera remplacé par Supabase Auth (Google, Apple, téléphone + OTP).
class AuthController extends ChangeNotifier {
  AppUser? _currentUser;
  UserRole? _pendingRole;

  AppUser? get currentUser => _currentUser;
  UserRole? get pendingRole => _pendingRole;
  bool get isLoggedIn => _currentUser != null;

  /// L'utilisateur a choisi son rôle mais n'a pas encore de compte.
  bool get needsOnboarding => isLoggedIn == false && _pendingRole != null;

  void selectRole(UserRole role) {
    _pendingRole = role;
    notifyListeners();
  }

  /// Connexion factice : crée un utilisateur à partir du rôle choisi.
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

  void signOut() {
    _currentUser = null;
    _pendingRole = null;
    notifyListeners();
  }
}
