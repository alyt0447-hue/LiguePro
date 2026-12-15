import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/data/mock_data.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/post_card.dart';
import 'widgets/stories_bar.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.brandGradient.createShader(bounds),
          child: const Text(
            'Ligue Pro',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 24,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Badge(
              label: const Text('3'),
              child: const Icon(Icons.mail_outline),
            ),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          children: [
            const StoriesBar(),
            const Divider(height: 1, color: AppColors.outline),
            for (final post in MockData.posts)
              PostCard(
                post: post,
                onAuthorTap: () => context.push('/profile/${post.author.id}'),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
