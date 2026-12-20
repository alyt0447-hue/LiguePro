import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_theme.dart';

/// Écran de connexion conforme à la maquette 1 :
/// logo, titre, Google / Apple / Téléphone + Code SMS,
/// puis sélection du rôle (Joueur, Scout, Club, Supporter, Admin).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  UserRole _role = UserRole.joueur;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 32),
            Center(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/logo.jpeg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppColors.brandGradient.createShader(bounds),
              child: const Text(
                'Bienvenue sur LiguePro',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Le réseau social du football malien. Soyez repéré.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
            const SizedBox(height: 28),
            _AuthButton(
              icon: Icons.g_mobiledata,
              label: 'Continuer avec Google',
              onPressed: () => _oauth(context, google: true),
            ),
            const SizedBox(height: 12),
            _AuthButton(
              icon: Icons.apple,
              label: 'Continuer avec Apple',
              onPressed: () => _oauth(context, google: false),
            ),
            const SizedBox(height: 12),
            _AuthButton(
              icon: Icons.phone_iphone,
              label: 'Téléphone + Code SMS',
              outlined: true,
              onPressed: () => context.push('/register'),
            ),
            const SizedBox(height: 20),
            // ── Email + mot de passe ──────────────────────────────
            Row(
              children: [
                Expanded(child: Divider(color: AppColors.outline)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'ou avec email',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: AppColors.outline)),
              ],
            ),
            const SizedBox(height: 16),
            if (_isSignUp)
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Nom complet',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
            if (_isSignUp) const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: _obscure,
              decoration: InputDecoration(
                hintText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              onSubmitted: (_) => _emailAuth(context),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : () => _emailAuth(context),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isSignUp ? 'Créer mon compte' : 'Se connecter'),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isSignUp = !_isSignUp),
              child: Text(
                _isSignUp
                    ? 'Déjà un compte ? Se connecter'
                    : 'Pas de compte ? S\'inscrire',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Je suis…',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final role in UserRole.values)
                  ChoiceChip(
                    label: Text(role.label),
                    selected: _role == role,
                    onSelected: (_) => setState(() => _role = role),
                    selectedColor: AppColors.vert.withValues(alpha: 0.25),
                    checkmarkColor: AppColors.vert,
                    side: BorderSide(
                      color: _role == role ? AppColors.vert : AppColors.outline,
                    ),
                    labelStyle: TextStyle(
                      color: _role == role ? AppColors.vert : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            // Bouton démo : visible uniquement sans backend Supabase
            if (!context.watch<AuthController>().useSupabase)
              ElevatedButton(
                onPressed: _continue,
                child: const Text('Entrer sur LiguePro (démo)'),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _oauth(BuildContext context, {required bool google}) async {
    try {
      final auth = context.read<AuthController>();
      if (google) {
        await auth.signInWithGoogle();
      } else {
        await auth.signInWithApple();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connexion impossible : $e')),
        );
      }
    }
  }

  Future<void> _emailAuth(BuildContext context) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || !email.contains('@') || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email valide + mot de passe 6 caractères min'),
        ),
      );
      return;
    }
    final auth = context.read<AuthController>();
    auth.selectRole(_role);
    setState(() => _loading = true);
    try {
      if (_isSignUp) {
        await auth.signUpWithEmail(
          email: email,
          password: password,
          displayName: _nameController.text.trim().isEmpty
              ? email.split('@').first
              : _nameController.text.trim(),
        );
      } else {
        await auth.signInWithEmail(email, password);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _continue() {
    final auth = context.read<AuthController>();
    auth.selectRole(_role);
    // Mode démo uniquement : avec Supabase, passer par Google/Apple/téléphone.
    if (!auth.useSupabase) auth.signInDemo();
  }
}

class _AuthButton extends StatelessWidget {
  const _AuthButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.outlined = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 28),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: BorderSide(
          color: outlined ? AppColors.outline : AppColors.textPrimary,
        ),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    );
  }
}
