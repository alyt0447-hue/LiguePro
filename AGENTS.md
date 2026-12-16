# LiguePro

Réseau social du football malien — Flutter (Android, iOS, Web PWA).
Backend prévu : Supabase (PostgreSQL + RLS) + Firebase (FCM), paiements FedaPay.

## Environnement

- Flutter SDK : `C:\src\flutter` (stable, channel stable)
- Lancer le SDK : ajouter `C:\src\flutter\bin` au PATH ou utiliser le chemin absolu.

## Commandes

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d web-server --web-port 8080   # aperçu web (mode mock)
flutter build web --release                  # build PWA

# Avec backend Supabase :
flutter run -d web-server --web-port 8080 \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...
```

## Supabase

- Client : `lib/core/supabase/supabase_client.dart` (init si clés présentes, sinon mode mock)
- Config : `lib/core/config/app_config.dart` — clés via `--dart-define` (jamais commitées)
- Schéma SQL : `supabase/schema.sql` — à exécuter dans Supabase Dashboard → SQL Editor
- Auth : `lib/core/auth/auth_controller.dart` — Google/Apple OAuth, téléphone+OTP
- Repositories : `lib/core/repositories/` — posts, players (fallback mock si hors-ligne)

## Structure

- `lib/core/theme/app_theme.dart` — palette tricolore (#009A44, #FCD116, #CE1126), thème sombre
- `lib/core/models/` — `UserRole` (5 rôles), `AppUser`, `PlayerProfile`, `Post`, `Story`, `SubscriptionPlan`
- `lib/core/data/mock_data.dart` — données fictives + grille tarifaire (section 4 du CDC)
- `lib/core/auth/auth_controller.dart` — session factice (à remplacer par Supabase Auth)
- `lib/core/router/app_router.dart` — routes go_router
- `lib/features/` — auth, feed (+ stories, posts), search (filtres recruteurs), messages, profile, subscription (FedaPay)

## Assets

- `assets/images/logo.jpeg` — logo officiel LiguePro
