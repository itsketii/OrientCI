import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/supabase_client.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local/database_helper.dart';

/// Affiché au démarrage pendant l'initialisation de la base SQLite.
/// Redirige automatiquement vers /dossier si une session est active,
/// sinon vers /login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
    _init();
  }

  Future<void> _init() async {
    // Assure que la DB est initialisée (seed données de démo si première fois)
    await DatabaseHelper.instance();
    // Laisse l'animation se terminer
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    context.go(SupabaseService.isLoggedIn ? '/dossier' : '/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OrientColors.navy,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 140,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.explore,
                    color: OrientColors.orange,
                    size: 80,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'ORIENTCI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Chaque affectation, tracée et juste.',
                  style: TextStyle(
                    color: Color(0xFFB7C0E6),
                    fontSize: 13,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
