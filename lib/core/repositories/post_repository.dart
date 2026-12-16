import '../models/app_models.dart';
import '../models/user_role.dart';
import '../data/mock_data.dart';
import '../supabase/supabase_client.dart';

/// Accès aux publications — Supabase si configuré, sinon mocks.
class PostRepository {
  PostRepository._();

  static bool get _online => SupabaseService.isReady;

  static Future<List<Post>> fetchFeed({int limit = 20}) async {
    if (!_online) return MockData.posts;

    final rows = await SupabaseService.instance.from('posts')
        .select('*, author:profiles!posts_author_id_fkey(*)')
        .order('created_at', ascending: false)
        .limit(limit);

    return [
      for (final r in rows as List)
        _postFromRow(Map<String, dynamic>.from(r as Map)),
    ];
  }

  static Future<void> createPost({
    required String authorId,
    required PostType type,
    required String caption,
    required String mediaUrl,
    int? videoDurationSec,
  }) async {
    if (!_online) return;
    await SupabaseService.instance.from('posts').insert({
      'author_id': authorId,
      'type': type.name,
      'caption': caption,
      'media_url': mediaUrl,
      'video_duration_sec': videoDurationSec,
    });
  }

  static Post _postFromRow(Map<String, dynamic> r) {
    final author = Map<String, dynamic>.from(r['author'] as Map? ?? {});
    return Post(
      id: r['id'] as String,
      author: AppUser(
        id: author['id'] as String? ?? '',
        username: author['username'] as String? ?? '',
        displayName: author['display_name'] as String? ?? '',
        role: _role(author['role']),
        isSubscribed: author['subscription_status'] == 'active',
        subscriptionPlan: author['subscription_plan'] as String?,
      ),
      type: r['type'] == 'video' ? PostType.video : PostType.photo,
      caption: r['caption'] as String? ?? '',
      createdAt: DateTime.parse(r['created_at'] as String),
      mediaUrl: r['media_url'] as String?,
      videoDuration: r['video_duration_sec'] != null
          ? Duration(seconds: r['video_duration_sec'] as int)
          : null,
      likeCount: r['like_count'] as int? ?? 0,
      commentCount: r['comment_count'] as int? ?? 0,
    );
  }

  static UserRole _role(dynamic v) => switch (v?.toString()) {
        'joueur' => UserRole.joueur,
        'recruteur' => UserRole.recruteur,
        'club' => UserRole.club,
        'super_admin' => UserRole.superAdmin,
        _ => UserRole.supporter,
      };
}
