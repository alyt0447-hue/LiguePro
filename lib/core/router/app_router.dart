import 'package:go_router/go_router.dart';

import '../auth/auth_controller.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/role_selection_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/messages/chat_screen.dart';
import '../../features/profile/player_profile_screen.dart';
import '../../features/subscription/subscription_screen.dart';

class AppRouter {
  AppRouter(this.auth);

  final AuthController auth;

  late final GoRouter router = GoRouter(
    initialLocation: '/login',
    refreshListenable: auth,
    redirect: (context, state) {
      final loggedIn = auth.isLoggedIn;
      final onAuthPage = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/role';

      if (!loggedIn && state.matchedLocation == '/home') {
        return '/login';
      }
      if (loggedIn && onAuthPage) {
        return '/home';
      }
      if (!loggedIn && state.matchedLocation == '/role' && !auth.needsOnboarding) {
        return '/login';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const SignupScreen()),
      GoRoute(
        path: '/role',
        builder: (_, _) => RoleSelectionScreen(auth: auth),
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => HomeShell(auth: auth),
      ),
      GoRoute(
        path: '/subscription',
        builder: (_, state) =>
            SubscriptionScreen(role: state.uri.queryParameters['role']),
      ),
      GoRoute(
        path: '/profile/:userId',
        builder: (_, state) =>
            PlayerProfileScreen(userId: state.pathParameters['userId']!),
      ),
      GoRoute(
        path: '/chat/:conversationId',
        builder: (_, state) =>
            ChatScreen(conversationId: state.pathParameters['conversationId']!),
      ),
    ],
  );
}
