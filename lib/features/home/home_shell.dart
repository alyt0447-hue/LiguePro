import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/models/user_role.dart';
import '../admin/admin_screen.dart';
import '../feed/feed_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';
import '../votes/votes_screen.dart';

/// Coquille principale — barre de navigation des maquettes :
/// Accueil · Recherche · (+) · Votes · Profil.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.auth});

  final AuthController auth;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  /// Index dans la barre du bas (0-4, le 2 étant le bouton « + »).
  int _navIndex = 0;

  late final List<Widget> _tabs = [
    FeedScreen(auth: widget.auth),
    const SearchScreen(),
    const VotesScreen(),
    ProfileScreen(auth: widget.auth),
  ];

  int get _tabIndex => _navIndex > 2 ? _navIndex - 1 : _navIndex;

  @override
  void initState() {
    super.initState();
    // Applique le rôle choisi lors de l'inscription (Supabase).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.auth.applyPendingRole();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Le Super-Admin a son propre tableau de bord.
    if (widget.auth.currentUser?.role == UserRole.superAdmin) {
      return const AdminScreen();
    }

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) {
          if (i == 2) {
            _onPublishTap(context);
            return;
          }
          setState(() => _navIndex = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Recherche',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline, size: 30),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.how_to_vote_outlined),
            label: 'Votes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _onPublishTap(BuildContext context) {
    final user = widget.auth.currentUser;
    final canPublish =
        user != null && (user.isSubscribed || user.role.isFree);
    if (canPublish) {
      // TODO(Sprint 2): ouvrir le sélecteur photo/vidéo + compression.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sélecteur média — Sprint 2')),
      );
    } else {
      // Restriction freemium : publication → écran d'abonnement.
      context.push('/subscription?role=${user?.role.name ?? 'joueur'}');
    }
  }
}
