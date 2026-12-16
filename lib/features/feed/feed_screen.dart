import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/models/app_models.dart';
import '../../core/repositories/post_repository.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/post_card.dart';
import 'widgets/stories_bar.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late Future<List<Post>> _feed = PostRepository.fetchFeed();

  Future<void> _refresh() async {
    setState(() => _feed = PostRepository.fetchFeed());
    await _feed;
  }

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
        onRefresh: _refresh,
        child: FutureBuilder(
          future: _feed,
          builder: (context, snapshot) {
            final posts = snapshot.data ?? const <Post>[];
            return ListView(
              children: [
                const StoriesBar(),
                const Divider(height: 1, color: AppColors.outline),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (posts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'Aucune publication pour le moment',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  for (final post in posts)
                    PostCard(
                      post: post,
                      onAuthorTap: () =>
                          context.push('/profile/${post.author.id}'),
                    ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}
