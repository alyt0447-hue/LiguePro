import '../models/app_models.dart';
import '../data/mock_data.dart';
import '../supabase/supabase_client.dart';

/// Recherche de joueurs pour les recruteurs — Supabase si configuré.
class PlayerRepository {
  PlayerRepository._();

  static bool get _online => SupabaseService.isReady;

  /// Recherche multicritère (section 3.3 du CDC).
  static Future<List<PlayerProfile>> search({
    String? query,
    String? position,
    int? minAge,
    int? maxAge,
    String? strongFoot,
    int? minHeight,
    String? region,
    String? club,
    int limit = 50,
  }) async {
    if (!_online) {
      // Fallback mock : applique les mêmes filtres côté client
      return MockData.playerProfiles.where((p) {
        if (position != null && p.position.name != position) return false;
        if (minAge != null && p.age < minAge) return false;
        if (maxAge != null && p.age > maxAge) return false;
        if (strongFoot != null &&
            strongFoot != 'Tous' &&
            p.strongFoot != strongFoot) {
          return false;
        }
        if (minHeight != null && p.heightCm < minHeight) return false;
        if (region != null && p.region != region) return false;
        if (club != null &&
            !p.currentClub.toLowerCase().contains(club.toLowerCase())) {
          return false;
        }
        return true;
      }).toList();
    }

    var q = SupabaseService.instance.from('player_profiles').select('''
      *,
      profile:profiles!player_profiles_user_id_fkey (
        id, username, display_name, role, avatar_url,
        is_verified, subscription_plan, subscription_status
      )
    ''');

    if (position != null) q = q.eq('position', position);
    if (minAge != null) q = q.gte('age', minAge);
    if (maxAge != null) q = q.lte('age', maxAge);
    if (strongFoot != null && strongFoot != 'Tous') {
      q = q.eq('strong_foot', strongFoot);
    }
    if (minHeight != null) q = q.gte('height_cm', minHeight);
    if (region != null) q = q.eq('region', region);
    if (club != null) q = q.ilike('current_club', '%$club%');

    final rows = await q.limit(limit);
    return [
      for (final r in rows as List)
        _profileFromRow(Map<String, dynamic>.from(r as Map)),
    ];
  }

  static PlayerProfile _profileFromRow(Map<String, dynamic> r) {
    return PlayerProfile(
      userId: r['user_id'] as String,
      position: _position(r['position']),
      secondaryPosition: r['secondary_position'] != null
          ? _position(r['secondary_position'])
          : null,
      strongFoot: r['strong_foot'] as String? ?? 'Droit',
      heightCm: r['height_cm'] as int? ?? 0,
      weightKg: r['weight_kg'] as int? ?? 0,
      age: r['age'] as int? ?? 0,
      currentClub: r['current_club'] as String? ?? '',
      region: r['region'] as String? ?? '',
      bio: r['bio'] as String?,
      postCount: r['post_count'] as int? ?? 0,
      followerCount: r['follower_count'] as int? ?? 0,
      profileViews: r['profile_views'] as int? ?? 0,
    );
  }

  // La base stocke les noms d'enum Dart (ailier, avantCentre, ...).
  static PlayerPosition _position(String? v) => switch (v) {
        'gardien' => PlayerPosition.gardien,
        'defenseurCentral' => PlayerPosition.defenseurCentral,
        'lateral' => PlayerPosition.lateral,
        'milieuDefensif' => PlayerPosition.milieuDefensif,
        'milieuOffensif' => PlayerPosition.milieuOffensif,
        'ailier' => PlayerPosition.ailier,
        'avantCentre' => PlayerPosition.avantCentre,
        _ => PlayerPosition.milieuOffensif,
      };
}
