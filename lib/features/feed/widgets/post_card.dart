import 'package:material_ui/material_ui.dart';

import '../../../core/data/mock_data.dart';
import '../../../core/models/app_models.dart';
import '../../../core/theme/app_theme.dart';

class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post, required this.onAuthorTap});

  final Post post;
  final VoidCallback onAuthorTap;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _liked = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final player = _playerFor(post.author.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête : nom + badge ✦ + « Poste · Club »
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          leading: GestureDetector(
            onTap: widget.onAuthorTap,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.surfaceVariant,
              child: Text(
                _initials(post.author.displayName),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          title: GestureDetector(
            onTap: widget.onAuthorTap,
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    post.author.displayName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (post.author.isSubscribed) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.verified, size: 16, color: AppColors.vert),
                ],
              ],
            ),
          ),
          subtitle: Text(
            player != null
                ? '${player.positionLabel} · ${post.author.displayName.split(' ').last}'
                : post.author.role.label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {},
          ),
        ),
        // Média : vidéo avec durée ou photo
        AspectRatio(
          aspectRatio: 4 / 5,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(color: AppColors.surfaceVariant),
              if (post.type == PostType.video) ...[
                const Center(
                  child: Icon(
                    Icons.play_circle_outline,
                    size: 72,
                    color: Colors.white70,
                  ),
                ),
                if (post.videoDuration != null)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _formatDuration(post.videoDuration!),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ] else
                const Center(
                  child: Icon(
                    Icons.image_outlined,
                    size: 72,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        // Actions : ♡ liker · 💬 commenter · ↗ partager · ⚑ sauvegarder
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  _liked ? Icons.favorite : Icons.favorite_border,
                  color: _liked ? AppColors.rouge : AppColors.textPrimary,
                ),
                onPressed: () => setState(() => _liked = !_liked),
              ),
              IconButton(
                icon: const Icon(Icons.mode_comment_outlined),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.send_outlined),
                onPressed: () {},
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  _saved ? Icons.bookmark : Icons.bookmark_border,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => setState(() => _saved = !_saved),
              ),
            ],
          ),
        ),
        // « 1 284 J'aime · légende »
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_formatCount(post.likeCount + (_liked ? 1 : 0))} J\'aime · ${post.caption}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                'Voir les ${post.commentCount} commentaires',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  PlayerProfile? _playerFor(String userId) {
    for (final p in MockData.playerProfiles) {
      if (p.userId == userId) return p;
    }
    return null;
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

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
