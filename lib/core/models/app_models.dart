/// Modèles de données du domaine LiguePro.
///
/// Pour l'instant ce sont des modèles simples ; ils seront branchés sur
/// Supabase (PostgreSQL + RLS) lors du Sprint 1/2.
library;

import 'user_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.role,
    this.avatarUrl,
    this.isSubscribed = false,
    this.subscriptionPlan,
  });

  final String id;
  final String username;
  final String displayName;
  final UserRole role;
  final String? avatarUrl;
  final bool isSubscribed;
  final String? subscriptionPlan;
}

/// Postes footballistiques utilisés par le moteur de recherche recruteurs
/// et les filtres du cahier des charges (section 3.3).
enum PlayerPosition {
  gardien('Gardien'),
  defenseurCentral('Défenseur central'),
  lateral('Latéral'),
  milieuDefensif('Milieu défensif'),
  milieuOffensif('Milieu offensif'),
  ailier('Ailier'),
  avantCentre('Avant-centre');

  const PlayerPosition(this.label);

  /// Version courte utilisée dans les maquettes (ex. « Ailier D »).
  final String label;

  String get shortLabel => switch (this) {
        PlayerPosition.gardien => 'Gardien',
        PlayerPosition.defenseurCentral => 'Défenseur',
        PlayerPosition.lateral => 'Latéral',
        PlayerPosition.milieuDefensif => 'Milieu D',
        PlayerPosition.milieuOffensif => 'Milieu O',
        PlayerPosition.ailier => 'Ailier',
        PlayerPosition.avantCentre => 'Avant-centre',
      };
}

/// Régions du Mali pour la recherche par localité (section 3.3).
const List<String> malianRegions = [
  'Bamako',
  'Sikasso',
  'Ségou',
  'Mopti',
  'Kayes',
  'Diaspora',
];

class PlayerProfile {
  const PlayerProfile({
    required this.userId,
    required this.position,
    this.secondaryPosition,
    required this.strongFoot,
    required this.heightCm,
    required this.weightKg,
    required this.age,
    required this.currentClub,
    required this.region,
    this.bio,
    this.postCount = 0,
    this.followerCount = 0,
    this.profileViews = 0,
  });

  final String userId;
  final PlayerPosition position;
  final PlayerPosition? secondaryPosition;
  final String strongFoot; // 'Droit' | 'Gauche' | 'Ambidextre'
  final int heightCm;
  final int weightKg;
  final int age;
  final String currentClub;
  final String region;
  final String? bio;
  final int postCount;
  final int followerCount;
  final int profileViews;

  /// Libellé de poste tel qu'affiché dans les maquettes (ex. « Ailier D »).
  String get positionLabel {
    final side = strongFoot == 'Gauche' ? 'G' : 'D';
    return switch (position) {
      PlayerPosition.ailier => 'Ailier $side',
      PlayerPosition.lateral => 'Latéral $side',
      _ => position.label,
    };
  }
}

class Post {
  const Post({
    required this.id,
    required this.author,
    required this.type,
    required this.caption,
    required this.createdAt,
    this.mediaUrl,
    this.videoDuration,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  final String id;
  final AppUser author;
  final PostType type;
  final String caption;
  final DateTime createdAt;
  final String? mediaUrl;
  final Duration? videoDuration;
  final int likeCount;
  final int commentCount;
}

enum PostType { photo, video }

class Story {
  const Story({required this.user, required this.mediaUrl, required this.createdAt});

  final AppUser user;
  final String mediaUrl;
  final DateTime createdAt;

  bool get isExpired => DateTime.now().difference(createdAt).inHours >= 24;
}

class Conversation {
  const Conversation({required this.id, required this.participant, this.lastMessage});

  final String id;
  final AppUser participant;
  final String? lastMessage;
}

// ── Sondages officiels (écran « Votes » des maquettes) ────────────────

class PollOption {
  const PollOption({required this.label, required this.votes});

  final String label;
  final int votes; // pourcentage 0-100
}

class Poll {
  const Poll({
    required this.id,
    required this.title,
    required this.question,
    required this.endsInLabel,
    required this.totalVotes,
    required this.options,
  });

  final String id;
  final String title;
  final String question;
  final String endsInLabel;
  final int totalVotes;
  final List<PollOption> options;
}

/// Actu de la Ligue 1 du Mali saisie via le CMS Super-Admin.
class NewsItem {
  const NewsItem({required this.tag, required this.text});

  final String tag;
  final String text;
}

// ── Super-Admin ────────────────────────────────────────────────────────

class AdminStats {
  const AdminStats({
    required this.monthlyRevenueFcfa,
    required this.activeSubscribers,
    required this.playersCount,
    required this.clubsCount,
  });

  final int monthlyRevenueFcfa;
  final int activeSubscribers;
  final int playersCount;
  final int clubsCount;
}

class Transaction {
  const Transaction({
    required this.userName,
    required this.planName,
    required this.amountFcfa,
    required this.method,
    required this.timeLabel,
  });

  final String userName;
  final String planName;
  final int amountFcfa;
  final String method;
  final String timeLabel;
}

// ── Abonnements ────────────────────────────────────────────────────────

class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.priceFcfa,
    required this.durationLabel,
    required this.features,
    this.isPopular = false,
  });

  final String id;
  final String name;
  final int priceFcfa;
  final String durationLabel;
  final List<String> features;
  final bool isPopular;
}
