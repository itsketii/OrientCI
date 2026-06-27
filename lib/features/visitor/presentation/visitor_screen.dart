import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class VisitorScreen extends StatelessWidget {
  const VisitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode visiteur'),
        actions: [
          IconButton(
            tooltip: 'Connexion',
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.login),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: OrientColors.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Accès public',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: OrientColors.navy,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Consultez les informations publiques ou envoyez un signalement anonyme. Connectez-vous pour accéder à votre dossier.',
                  style: TextStyle(
                    fontSize: 12,
                    color: OrientColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _VisitorAction(
            icon: Icons.work_outline,
            title: 'Postes vacants',
            subtitle: 'Consulter les besoins déclarés',
            onTap: () => context.push('/postes'),
          ),
          const SizedBox(height: 8),
          _VisitorAction(
            icon: Icons.shield_outlined,
            title: 'Signalement anonyme',
            subtitle: 'Envoyer une alerte chiffrée',
            onTap: () => context.push('/signalement'),
          ),
          const SizedBox(height: 8),
          _VisitorAction(
            icon: Icons.person_add_alt_1,
            title: 'Créer un compte',
            subtitle: 'Inscription enseignant ou administration',
            onTap: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}

class _VisitorAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _VisitorAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: OrientColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: OrientColors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: OrientColors.orange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: OrientColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: OrientColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
