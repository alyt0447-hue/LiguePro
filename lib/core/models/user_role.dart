/// Les 5 profils définis dans le cahier des charges (section 2).
enum UserRole {
  joueur,
  recruteur,
  club,
  supporter,
  superAdmin;

  String get label => switch (this) {
        UserRole.joueur => 'Joueur',
        UserRole.recruteur => 'Scout',
        UserRole.club => 'Club',
        UserRole.supporter => 'Supporter',
        UserRole.superAdmin => 'Admin',
      };

  String get description => switch (this) {
        UserRole.joueur =>
          'Publiez vos séquences, partagez vos stats et soyez repéré.',
        UserRole.recruteur =>
          'Recherchez les talents du Mali et à l\'étranger.',
        UserRole.club =>
          'Valorisez vos jeunes talents et annoncez vos détections.',
        UserRole.supporter =>
          'Suis l\'actualité du football malien et participe aux votes.',
        UserRole.superAdmin =>
          'Supervisez la plateforme, les finances et la Ligue 1.',
      };

  /// Un compte freemium : le supporter navigue librement sans abonnement.
  bool get isFree => this == UserRole.supporter || this == UserRole.club;
}
