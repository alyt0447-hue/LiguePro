import 'package:material_ui/material_ui.dart';

import '../../core/data/mock_data.dart';
import '../../core/theme/app_theme.dart';

/// Tableau de bord Super-Admin (écran 7 des maquettes).
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  static const _menuItems = [
    'Transactions',
    'Comptes certifiés',
    'Ligue 1 (CMS)',
    'Transferts',
    'Sondages',
    'Modération',
  ];

  @override
  Widget build(BuildContext context) {
    final stats = MockData.adminStats;
    return Scaffold(
      appBar: AppBar(title: const Text('Super-Admin')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Tableau de bord',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
          ),
          const SizedBox(height: 16),
          // Menu latéral en grille
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in _menuItems)
                ActionChip(
                  avatar: const Icon(Icons.circle, size: 8, color: AppColors.vert),
                  label: Text(item),
                  onPressed: () {},
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.outline),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Revenus du mois',
                  value: '${_formatM(stats.monthlyRevenueFcfa)} M FCFA',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Abonnés actifs',
                  value: _formatCount(stats.activeSubscribers),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Joueurs',
                  value: _formatCount(stats.playersCount),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Clubs',
                  value: _formatCount(stats.clubsCount),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Dernières transactions',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          for (final tx in MockData.recentTransactions)
            Card(
              color: AppColors.surface,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  tx.userName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${tx.planName} · ${tx.method} · ${tx.timeLabel}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                trailing: Text(
                  '${_formatFcfa(tx.amountFcfa)} FCFA',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.or,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatM(int fcfa) {
    final m = fcfa / 1000000;
    return m.toStringAsFixed(m >= 10 ? 0 : 2).replaceAll('.', ',');
  }

  String _formatCount(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1).replaceAll('.', ',')}K';
    }
    return '$n';
  }

  String _formatFcfa(int n) {
    final s = n.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
