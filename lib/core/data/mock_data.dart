import '../models/app_models.dart';
import '../models/user_role.dart';

/// Données fictives calquées sur les maquettes Figma.
/// Seront remplacées par Supabase (tables `posts`, `stories`, `users`...).
class MockData {
  MockData._();

  static const AppUser currentUser = AppUser(
    id: 'u-me',
    username: 'moussa.tr',
    displayName: 'Moussa Traoré',
    role: UserRole.joueur,
    isSubscribed: true,
    subscriptionPlan: 'Annuel',
  );

  static const List<AppUser> users = [
    AppUser(
      id: 'u-moussa',
      username: 'moussa.tr',
      displayName: 'Moussa Traoré',
      role: UserRole.joueur,
      isSubscribed: true,
      subscriptionPlan: 'Annuel',
    ),
    AppUser(
      id: 'u-sekou',
      username: 'sekou.d',
      displayName: 'Sékou Diarra',
      role: UserRole.joueur,
      isSubscribed: true,
      subscriptionPlan: 'Trimestriel',
    ),
    AppUser(
      id: 'u-ibra',
      username: 'ibra.sangare',
      displayName: 'Ibrahima Sangaré',
      role: UserRole.joueur,
      isSubscribed: true,
      subscriptionPlan: 'Mensuel',
    ),
    AppUser(
      id: 'u-oumar',
      username: 'oumar.k',
      displayName: 'Oumar Keïta',
      role: UserRole.joueur,
    ),
    AppUser(
      id: 'u-adama',
      username: 'adama.c',
      displayName: 'Adama Coulibaly',
      role: UserRole.joueur,
    ),
    AppUser(
      id: 'u-club',
      username: 'djoliba.ac',
      displayName: 'Djoliba AC',
      role: UserRole.club,
    ),
    AppUser(
      id: 'u-scout',
      username: 'scout.dakar',
      displayName: 'Scout — A. Diop',
      role: UserRole.recruteur,
      isSubscribed: true,
      subscriptionPlan: 'Annuel',
    ),
  ];

  static const List<PlayerProfile> playerProfiles = [
    PlayerProfile(
      userId: 'u-moussa',
      position: PlayerPosition.ailier,
      secondaryPosition: PlayerPosition.avantCentre,
      strongFoot: 'Droit',
      heightCm: 178,
      weightKg: 72,
      age: 21,
      currentClub: 'Djoliba AC',
      region: 'Bamako',
      bio: 'Ailier droit · international U23',
    ),
    PlayerProfile(
      userId: 'u-sekou',
      position: PlayerPosition.avantCentre,
      strongFoot: 'Gauche',
      heightCm: 184,
      weightKg: 78,
      age: 19,
      currentClub: 'Stade Malien',
      region: 'Sikasso',
    ),
    PlayerProfile(
      userId: 'u-ibra',
      position: PlayerPosition.milieuOffensif,
      strongFoot: 'Droit',
      heightCm: 176,
      weightKg: 70,
      age: 22,
      currentClub: 'AS Réal Bamako',
      region: 'Bamako',
    ),
    PlayerProfile(
      userId: 'u-oumar',
      position: PlayerPosition.lateral,
      strongFoot: 'Gauche',
      heightCm: 173,
      weightKg: 66,
      age: 23,
      currentClub: 'USM Alger',
      region: 'Ségou',
    ),
    PlayerProfile(
      userId: 'u-adama',
      position: PlayerPosition.gardien,
      strongFoot: 'Droit',
      heightCm: 190,
      weightKg: 85,
      age: 24,
      currentClub: 'Djoliba AC',
      region: 'Kayes',
    ),
  ];

  static final List<Post> posts = [
    Post(
      id: 'p1',
      author: users[2], // Ibrahima Sangaré
      type: PostType.video,
      caption: 'Doublé ce week-end en Ligue 1 ! #Mali #LiguePro',
      createdAt: _hoursAgo(3),
      mediaUrl: null,
      videoDuration: const Duration(seconds: 48),
      likeCount: 1284,
      commentCount: 96,
    ),
    Post(
      id: 'p2',
      author: users[0], // Moussa Traoré
      type: PostType.video,
      caption: 'Entraînement du matin — prep pour le clássico 🇲🇱',
      createdAt: _hoursAgo(8),
      mediaUrl: null,
      videoDuration: const Duration(seconds: 32),
      likeCount: 967,
      commentCount: 41,
    ),
    Post(
      id: 'p3',
      author: users[5], // Djoliba AC
      type: PostType.photo,
      caption:
          'Victoire 2-1 face au Stade Malien ! Superbe deuxième mi-temps. 🔴⚪',
      createdAt: _hoursAgo(26),
      mediaUrl: null,
      likeCount: 3210,
      commentCount: 214,
    ),
  ];

  static final List<Conversation> conversations = [
    Conversation(
      id: 'c1',
      participant: users[6],
      lastMessage: 'Ta vidéo est très bonne, on te recontacte !',
    ),
    Conversation(
      id: 'c2',
      participant: users[1],
      lastMessage: 'Merci pour la vidéo, bonne continuation 🔥',
    ),
  ];

  // ── Sondages & Ligue 1 (écran 5 des maquettes) ──────────────────────

  static const List<Poll> polls = [
    Poll(
      id: 'poll-ailier',
      title: 'MEILLEUR AILIER — DÉCEMBRE',
      question: 'Quel est le meilleur ailier du mois ?',
      endsInLabel: 'se termine dans 3 j',
      totalVotes: 4218,
      options: [
        PollOption(label: 'Moussa Traoré', votes: 38),
        PollOption(label: 'Sékou Diarra', votes: 29),
        PollOption(label: 'Ibrahima Sangaré', votes: 21),
        PollOption(label: 'Oumar Keïta', votes: 12),
      ],
    ),
  ];

  static const List<NewsItem> newsItems = [
    NewsItem(
      tag: 'Actualité Ligue 1',
      text:
          'Journée 14 : Djoliba 2–1 Stade Malien. Mercato : Sékou Diarra rejoint l\'AS Réal.',
    ),
    NewsItem(
      tag: 'Mercato',
      text:
          'Oumar Keïta prolonge jusqu\'en 2028 avec l\'USM Alger. Annonce officielle.',
    ),
  ];

  // ── Super-Admin (écran 7 des maquettes) ─────────────────────────────

  static const AdminStats adminStats = AdminStats(
    monthlyRevenueFcfa: 2480000,
    activeSubscribers: 1192,
    playersCount: 8640,
    clubsCount: 42,
  );

  static const List<Transaction> recentTransactions = [
    Transaction(
      userName: 'Moussa Traoré',
      planName: 'Annuel',
      amountFcfa: 17500,
      method: 'Orange Money',
      timeLabel: 'il y a 2 h',
    ),
    Transaction(
      userName: 'Scout — A. Diop',
      planName: 'Annuel',
      amountFcfa: 25000,
      method: 'Visa/MC',
      timeLabel: 'il y a 5 h',
    ),
    Transaction(
      userName: 'Sékou Diarra',
      planName: 'Trimestriel',
      amountFcfa: 5000,
      method: 'Moov Money',
      timeLabel: 'hier',
    ),
  ];

  /// Grille tarifaire du cahier des charges (section 4).
  static const List<SubscriptionPlan> playerPlans = [
    SubscriptionPlan(
      id: 'joueur_gratuit',
      name: 'Gratuit',
      priceFcfa: 0,
      durationLabel: 'Permanent',
      features: [
        'Consultation illimitée du fil d\'actualité',
        'Likes, commentaires et votes aux sondages',
      ],
    ),
    SubscriptionPlan(
      id: 'joueur_mensuel',
      name: 'Mensuel',
      priceFcfa: 2000,
      durationLabel: '/ mois',
      features: ['Posts, Stories, DM', 'Vidéos jusqu\'à 60 sec'],
      isPopular: false,
    ),
    SubscriptionPlan(
      id: 'joueur_trimestriel',
      name: 'Trimestriel',
      priceFcfa: 5000,
      durationLabel: '/ trimestre',
      features: [
        'Vidéos jusqu\'à 2 min',
        'Badge joueur vérifié',
        'Boost de visibilité +20%',
      ],
      isPopular: true,
    ),
    SubscriptionPlan(
      id: 'joueur_semestriel',
      name: 'Semestriel',
      priceFcfa: 10000,
      durationLabel: '/ semestre',
      features: [
        'Vidéos Highlights jusqu\'à 3 min',
        'Statistiques de vues du profil',
        'Mise en avant +50%',
      ],
      isPopular: false,
    ),
    SubscriptionPlan(
      id: 'joueur_annuel',
      name: 'Annuel',
      priceFcfa: 17500,
      durationLabel: '/ an',
      features: [
        'Vidéos Full HD jusqu\'à 5 min',
        'Badge doré Joueur Élite',
        'Tête des recherches recruteurs',
      ],
      isPopular: false,
    ),
  ];

  static const List<SubscriptionPlan> recruiterPlans = [
    SubscriptionPlan(
      id: 'recruteur_mensuel',
      name: 'Mensuel',
      priceFcfa: 2500,
      durationLabel: '/ mois',
      features: [
        'Recherche multicritère par poste',
        'Messagerie directe illimitée',
        'Classements par poste',
      ],
      isPopular: false,
    ),
    SubscriptionPlan(
      id: 'recruteur_trimestriel',
      name: 'Trimestriel',
      priceFcfa: 10000,
      durationLabel: '/ trimestre',
      features: [
        'Shortlists et notes de scouting',
        'Téléchargement des vidéos',
      ],
      isPopular: true,
    ),
    SubscriptionPlan(
      id: 'recruteur_semestriel',
      name: 'Semestriel',
      priceFcfa: 17500,
      durationLabel: '/ semestre',
      features: ['Alertes automatiques nouveaux talents'],
      isPopular: false,
    ),
    SubscriptionPlan(
      id: 'recruteur_annuel',
      name: 'Annuel',
      priceFcfa: 25000,
      durationLabel: '/ an',
      features: [
        'Badge Recruteur Certifié',
        'Export PDF des fiches joueurs',
        'Assistance dédiée',
      ],
      isPopular: false,
    ),
  ];

  static DateTime _hoursAgo(int hours) =>
      DateTime.now().subtract(Duration(hours: hours));
}
