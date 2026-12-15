import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/mock_data.dart';
import '../../core/models/app_models.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_theme.dart';

/// Paywall « Débloquez la publication » (maquette 6) + grille tarifaire
/// complète (section 4 du CDC). Paiement FedaPay — Sprint 4.
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key, this.role});

  /// Nom du rôle en query param ('joueur', 'recruteur', ...).
  final String? role;

  bool get _isRecruiter => role == UserRole.recruteur.name;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: _isRecruiter ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.pop(),
          ),
        ),
        body: TabBarView(
          children: [
            _PlansView(plans: MockData.playerPlans, audience: 'Joueur'),
            _PlansView(plans: MockData.recruiterPlans, audience: 'Recruteur'),
          ],
        ),
      ),
    );
  }
}

class _PlansView extends StatelessWidget {
  const _PlansView({required this.plans, required this.audience});

  final List<SubscriptionPlan> plans;
  final String audience;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const Text('🔒', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 8),
        const Text(
          'Débloquez la publication',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26),
        ),
        const SizedBox(height: 4),
        Text(
          'Choisis une formule $audience pour publier, envoyer des messages '
          'et être visible par les recruteurs.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        for (final plan in plans) _PlanCard(plan: plan),
        const SizedBox(height: 16),
        // Moyens de paiement FedaPay
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _PaymentMethod(icon: Icons.phone_android, label: 'Orange Money'),
              _PaymentMethod(icon: Icons.phone_iphone, label: 'Moov Money'),
              _PaymentMethod(icon: Icons.credit_card, label: 'Visa/MC'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => _checkout(context),
          icon: const Icon(Icons.lock_outline, size: 18),
          label: const Text('Payer avec FedaPay'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Paiement sécurisé · Orange Money, Moov Money, Visa & Mastercard',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  void _checkout(BuildContext context) {
    // TODO(Sprint 4): checkout FedaPay + webhook de confirmation.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Paiement FedaPay — bientôt disponible')),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final SubscriptionPlan plan;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: plan.isPopular ? AppColors.or : AppColors.outline,
          width: plan.isPopular ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  plan.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                if (plan.isPopular) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'POPULAIRE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  plan.priceFcfa == 0
                      ? 'Gratuit'
                      : '${_formatFcfa(plan.priceFcfa)} FCFA',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    color:
                        plan.priceFcfa == 0 ? AppColors.textSecondary : AppColors.or,
                  ),
                ),
              ],
            ),
            Text(
              plan.durationLabel,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
            for (final feature in plan.features)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: AppColors.vert,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        feature,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            if (plan.priceFcfa > 0) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _checkout(context, plan),
                  child: const Text('Choisir'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatFcfa(int amount) {
    final s = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  void _checkout(BuildContext context, SubscriptionPlan plan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Paiement FedaPay — ${plan.name} (${plan.priceFcfa} FCFA)'),
      ),
    );
  }
}

class _PaymentMethod extends StatelessWidget {
  const _PaymentMethod({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 26),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
