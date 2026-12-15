import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/data/mock_data.dart';
import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    final matches = MockData.playerProfiles
        .where((p) => p.userId == user?.id)
        .toList();
    final player = matches.isEmpty ? null : matches.first;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(user?.username ?? ''),
          actions: [
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _showMenu(context),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.textPrimary,
            tabs: [
              Tab(icon: Icon(Icons.grid_on)),
              Tab(icon: Icon(Icons.video_library_outlined)),
              Tab(icon: Icon(Icons.bookmark_border)),
            ],
          ),
        ),
        body: ListView(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.surfaceVariant,
                child: const Icon(Icons.person, size: 40, color: AppColors.textSecondary),
              ),
              title: Text(
                user?.displayName ?? '',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              subtitle: Text(
                '${user?.role.label ?? ''}'
                '${user?.isSubscribed == true ? ' · ${user!.subscriptionPlan}' : ''}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              trailing: FilledButton.tonal(
                onPressed: () => context.push('/subscription?role=${user?.role.name}'),
                child: Text(user?.isSubscribed == true ? 'Gérer' : 'S\'abonner'),
              ),
            ),
            if (player != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  color: AppColors.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fiche technique',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _chip(player.positionLabel),
                            _chip('${player.age} ans'),
                            _chip('${player.heightCm} cm'),
                            _chip('Pied ${player.strongFoot}'),
                            _chip(player.currentClub),
                            _chip(player.region),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemCount: 6,
              itemBuilder: (_, _) => Container(
                color: AppColors.surfaceVariant,
                child: const Icon(
                  Icons.image_outlined,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: AppColors.surfaceVariant,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.rouge),
              title: const Text('Se déconnecter'),
              onTap: () {
                auth.signOut();
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
