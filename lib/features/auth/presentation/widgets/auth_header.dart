import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Bandeau d'en-tête commun à tous les écrans d'authentification.
/// Dégradé marine + cercle décoratif évoquant la boussole du logo, et
/// un fin trait orange en pied de bandeau — la signature visuelle
/// d'OrientCI déclinée sur chaque écran pour rester cohérente.
class AuthHeader extends StatelessWidget {
  final String subtitle;
  const AuthHeader({super.key, this.subtitle = 'Chaque affectation, tracée et juste.'});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 26),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [OrientColors.navy, OrientColors.navyDark],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 52,
                  errorBuilder: (_, __, ___) => Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                        child: const Icon(Icons.explore, color: OrientColors.orange, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'ORIENTCI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(subtitle, style: const TextStyle(color: Color(0xFFB7C0E6), fontSize: 13)),
                const SizedBox(height: 14),
                Container(
                  width: 36,
                  height: 3,
                  decoration: BoxDecoration(
                    color: OrientColors.orange,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          // Cercle décoratif — touche graphique discrète, jamais au
          // premier plan, pour éviter toute illisibilité du texte.
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicateur d'étapes réutilisé par l'inscription (3 étapes).
class StepDots extends StatelessWidget {
  final int total;
  final int current;
  const StepDots({super.key, required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i <= current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 6),
          width: i == current ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? OrientColors.orange : OrientColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
