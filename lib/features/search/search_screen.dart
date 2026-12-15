import 'package:material_ui/material_ui.dart';

import '../../core/data/mock_data.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_theme.dart';

/// Moteur de recherche multicritère — maquette 4 « RECHERCHE RECRUTEUR ».
/// Postes : Ailier, Gardien, Défenseur, Milieu, Attaquant + tranches d'âge,
/// région, pied fort, taille. Usage complet réservé aux Scouts abonnés.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  PlayerPosition? _position;
  String? _ageRange;
  String? _region;
  String _strongFoot = 'Tous';
  double _minHeight = 150;

  static const _positions = [
    (null, 'Tous'),
    (PlayerPosition.ailier, 'Ailier'),
    (PlayerPosition.gardien, 'Gardien'),
    (PlayerPosition.defenseurCentral, 'Défenseur'),
    (PlayerPosition.milieuDefensif, 'Milieu'),
    (PlayerPosition.avantCentre, 'Attaquant'),
  ];

  static const _ages = [null, '16–19 ans', '20–23 ans', '24 ans +'];

  List<PlayerProfile> get _results {
    return MockData.playerProfiles.where((p) {
      if (_position != null) {
        final matches = p.position == _position ||
            p.secondaryPosition == _position;
        if (!matches) return false;
      }
      if (_region != null && p.region != _region) return false;
      if (_strongFoot != 'Tous' && p.strongFoot != _strongFoot) return false;
      if (p.heightCm < _minHeight) return false;
      if (_ageRange != null) {
        final (min, max) = _parseAge(_ageRange!);
        if (p.age < min || p.age > max) return false;
      }
      final q = _queryController.text.trim().toLowerCase();
      if (q.isNotEmpty && !p.currentClub.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  (int, int) _parseAge(String label) => switch (label) {
        '16–19 ans' => (16, 19),
        '20–23 ans' => (20, 23),
        _ => (24, 45),
      };

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(title: const Text('Moteur de recherche')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _queryController,
            decoration: const InputDecoration(
              hintText: 'Rechercher un talent…',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          // Chips postes
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (pos, label) in _positions)
                _Chip(
                  label: label,
                  selected: _position == pos,
                  onTap: () => setState(() => _position = pos),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Chips âges
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final age in _ages)
                _Chip(
                  label: age ?? 'Tous âges',
                  selected: _ageRange == age,
                  onTap: () => setState(() => _ageRange = age),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Chips régions
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                label: 'Toutes régions',
                selected: _region == null,
                onTap: () => setState(() => _region = null),
              ),
              for (final r in malianRegions)
                _Chip(
                  label: r,
                  selected: _region == r,
                  onTap: () => setState(() => _region = r),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Pied + taille
          Row(
            children: [
              for (final foot in ['Tous', 'Droit', 'Gauche', 'Ambidextre'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _Chip(
                    label: foot,
                    selected: _strongFoot == foot,
                    onTap: () => setState(() => _strongFoot = foot),
                  ),
                ),
              const Spacer(),
              Text(
                '≥ ${_minHeight.round()} cm',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Slider(
            value: _minHeight,
            min: 150,
            max: 210,
            divisions: 12,
            activeColor: AppColors.vert,
            label: '${_minHeight.round()} cm',
            onChanged: (v) => setState(() => _minHeight = v),
          ),
          const SizedBox(height: 8),
          Text(
            '${results.length} joueurs correspondent',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          for (final player in results) _PlayerCard(player: player),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.vert.withValues(alpha: 0.25),
      checkmarkColor: AppColors.vert,
      side: BorderSide(color: selected ? AppColors.vert : AppColors.outline),
      labelStyle: TextStyle(
        color: selected ? AppColors.vert : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

/// Carte résultat : « Moussa Traoré ✦ Ailier D · 21 ans · Droit · Bamako ★ »
class _PlayerCard extends StatelessWidget {
  const _PlayerCard({required this.player});

  final PlayerProfile player;

  @override
  Widget build(BuildContext context) {
    AppUser? user;
    for (final u in MockData.users) {
      if (u.id == player.userId) user = u;
    }
    final isElite = user?.subscriptionPlan == 'Annuel';

    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceVariant,
          child: Text(
            user?.displayName.isNotEmpty == true
                ? user!.displayName.characters.first
                : '?',
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                user?.displayName ?? 'Joueur',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (user?.isSubscribed == true) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.verified,
                size: 15,
                color: isElite ? AppColors.or : AppColors.vert,
              ),
            ],
          ],
        ),
        subtitle: Text(
          '${player.positionLabel} · ${player.age} ans · '
          '${player.strongFoot} · ${player.region}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(Icons.star_border, color: AppColors.or),
        onTap: () {},
      ),
    );
  }
}
