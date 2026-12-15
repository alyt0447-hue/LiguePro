import 'package:material_ui/material_ui.dart';

import '../../core/data/mock_data.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_theme.dart';

/// Écran « Votes » des maquettes : sondages officiels + actu Ligue 1.
/// Le vote est réservé aux supporters (freemium) et à tous les abonnés.
class VotesScreen extends StatelessWidget {
  const VotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sondages officiels'),
          bottom: const TabBar(
            indicatorColor: AppColors.vert,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(text: '11 Type du mois'),
              Tab(text: 'Top 10 postes'),
              Tab(text: 'Homme du match'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _PollList(polls: MockData.polls),
            _PlaceholderTab(text: 'Classement Top 10 par poste'),
            _PlaceholderTab(text: 'Vote Homme du match'),
          ],
        ),
      ),
    );
  }
}

class _PollList extends StatelessWidget {
  const _PollList({required this.polls});

  final List<Poll> polls;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final poll in polls) _PollCard(poll: poll),
        const SizedBox(height: 16),
        const _NewsSection(),
      ],
    );
  }
}

class _PollCard extends StatefulWidget {
  const _PollCard({required this.poll});

  final Poll poll;

  @override
  State<_PollCard> createState() => _PollCardState();
}

class _PollCardState extends State<_PollCard> {
  String? _votedOption;

  @override
  Widget build(BuildContext context) {
    final poll = widget.poll;
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              poll.title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                color: AppColors.or,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              poll.question,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 12),
            for (final option in poll.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PollOptionButton(
                  option: option,
                  voted: _votedOption == option.label,
                  hasVoted: _votedOption != null,
                  onTap: _votedOption == null
                      ? () => setState(() => _votedOption = option.label)
                      : null,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              '${_formatVotes(poll.totalVotes)} votes · ${poll.endsInLabel}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatVotes(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1).replaceAll('.', ',')}K';
    return '$n';
  }
}

class _PollOptionButton extends StatelessWidget {
  const _PollOptionButton({
    required this.option,
    required this.voted,
    required this.hasVoted,
    required this.onTap,
  });

  final PollOption option;
  final bool voted;
  final bool hasVoted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: voted
              ? AppColors.vert.withValues(alpha: 0.2)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: voted ? AppColors.vert : AppColors.outline,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                style: TextStyle(
                  fontWeight: voted ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              '${option.votes}%',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: voted ? AppColors.vert : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsSection extends StatelessWidget {
  const _NewsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actualité Ligue 1',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 10),
        for (final news in MockData.newsItems)
          Card(
            color: AppColors.surface,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.vert.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      news.tag,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.vert,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(news.text, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}
