import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Barre de Stories 24h — « Ton statut » puis les stories des contacts.
class StoriesBar extends StatelessWidget {
  const StoriesBar({super.key});

  static const _stories = [
    ('Moussa', null),
    ('Stade M.', null),
    ('Djoliba', null),
    ('Aminata', null),
    ('Cheick', null),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        children: [
          // « Ton statut » — première pastille, toujours visible
          _StoryItem(
            name: 'Ton statut',
            isMe: true,
            onTap: () {},
          ),
          for (final (name, _) in _stories)
            _StoryItem(name: name, onTap: () {}),
        ],
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  const _StoryItem({required this.name, required this.onTap, this.isMe = false});

  final String name;
  final VoidCallback onTap;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 68,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isMe ? null : AppColors.brandGradient,
                color: isMe ? AppColors.surfaceVariant : null,
              ),
              child: CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.surfaceVariant,
                child: isMe
                    ? const Icon(Icons.add, color: AppColors.vert)
                    : Text(
                        name.characters.first,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 24,
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
