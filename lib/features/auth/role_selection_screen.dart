import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_theme.dart';

/// Choix du profil (section 2 du cahier des charges : 5 rôles).
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Choisis ton profil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final role in UserRole.values)
            _RoleCard(
              role: role,
              onTap: () {
                auth.selectRole(role);
                // Comptes gratuits : supporter et club passent directement.
                // Joueur et recruteur sont invités à compléter leur profil.
                auth.signInDemo();
              },
            ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role, required this.onTap});

  final UserRole role;
  final VoidCallback onTap;

  IconData get _icon => switch (role) {
        UserRole.joueur => Icons.sports_soccer,
        UserRole.recruteur => Icons.search,
        UserRole.club => Icons.shield,
        UserRole.supporter => Icons.favorite,
        UserRole.superAdmin => Icons.admin_panel_settings,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceVariant,
          child: Icon(_icon, color: AppColors.vert),
        ),
        title: Text(
          role.label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        subtitle: Text(role.description),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}
