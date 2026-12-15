import 'package:material_ui/material_ui.dart';

import '../../core/data/mock_data.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_theme.dart';

/// Profil public d'un joueur — maquette 3 :
/// avatar + badge, stats (Posts / Abonnés / Vues profil),
/// boutons Suivre / Message, CV SPORTIF en grille.
class PlayerProfileScreen extends StatelessWidget {
  const PlayerProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    AppUser? user;
    for (final u in MockData.users) {
      if (u.id == userId) user = u;
    }
    PlayerProfile? player;
    for (final p in MockData.playerProfiles) {
      if (p.userId == userId) player = p;
    }
    if (user == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Profil introuvable')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(user.username),
        actions: [
          IconButton(icon: const Icon(Icons.send_outlined), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // En-tête : avatar + nom + badge + club/ville
          Row(
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: AppColors.surfaceVariant,
                child: Text(
                  _initials(user.displayName),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        if (user.isSubscribed) ...[
                          const SizedBox(width: 6),
                          _EliteBadge(plan: user.subscriptionPlan),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      player != null
                          ? '${player.currentClub} · ${player.region}, Mali'
                          : user.role.label,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Stats : Posts · Abonnés · Vues profil
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Stat(
                value: '${player?.postCount ?? 0}',
                label: 'Posts',
              ),
              _Stat(
                value: _formatCount(player?.followerCount ?? 0),
                label: 'Abonnés',
              ),
              _Stat(
                value: _formatCount(player?.profileViews ?? 0),
                label: 'Vues profil',
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Boutons Suivre / Message
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.outline),
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Suivre'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vert,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Message'),
                ),
              ),
            ],
          ),
          if (player != null) ...[
            const SizedBox(height: 24),
            // CV SPORTIF en grille (Poste / Pied / Taille / Âge)
            const Text(
              'CV SPORTIF',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _CvCell(
                            label: 'Poste',
                            value: player.positionLabel,
                          ),
                        ),
                        Expanded(
                          child: _CvCell(label: 'Pied', value: player.strongFoot),
                        ),
                        Expanded(
                          child: _CvCell(
                            label: 'Taille',
                            value: '${player.heightCm} cm',
                          ),
                        ),
                        Expanded(
                          child: _CvCell(label: 'Âge', value: '${player.age} ans'),
                        ),
                      ],
                    ),
                    const Divider(color: AppColors.outline, height: 24),
                    _CvRow(
                      'Poste secondaire',
                      player.secondaryPosition?.label ?? '—',
                    ),
                    _CvRow('Poids', '${player.weightKg} kg'),
                    _CvRow('Club actuel', player.currentClub),
                    _CvRow('Région', player.region),
                    if (player.bio != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          player.bio!,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          // Grille des publications
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: 9,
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
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return name.isEmpty ? '?' : name[0];
  }

  String _formatCount(int n) {
    if (n >= 1000) {
      final v = n / 1000;
      return '${v.toStringAsFixed(v >= 10 ? 0 : 1).replaceAll('.', ',')}K';
    }
    return '$n';
  }
}

class _EliteBadge extends StatelessWidget {
  const _EliteBadge({required this.plan});

  final String? plan;

  @override
  Widget build(BuildContext context) {
    final isGold = plan == 'Annuel';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: isGold
            ? const LinearGradient(
                colors: [Color(0xFFFCD116), Color(0xFFE6B800)],
              )
            : AppColors.brandGradient,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isGold ? 'JOUEUR ÉLITE' : 'VÉRIFIÉ',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.black,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}

class _CvCell extends StatelessWidget {
  const _CvCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}

class _CvRow extends StatelessWidget {
  const _CvRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
