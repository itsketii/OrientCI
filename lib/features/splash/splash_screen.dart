import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/firebase/firebase_service.dart';
import '../../core/theme/app_theme.dart';
import '../../routing/role.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([
      FirebaseService.init().catchError((e) {
        debugPrint('FirebaseService init error: $e');
      }),
      Future.delayed(const Duration(seconds: 3)),
    ]);

    if (!mounted) return;
    if (!FirebaseService.isLoggedIn) {
      context.go('/login');
      return;
    }
    final role = OrientRoleX.fromString(FirebaseService.currentRole);
    context.go(role.homeRoute);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [OrientColors.navy, OrientColors.navyDark],
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 130,
                  errorBuilder: (_, __, ___) => Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                      border: Border.all(color: OrientColors.orange.withValues(alpha: 0.4)),
                    ),
                    child: const Icon(Icons.explore, color: OrientColors.orange, size: 44),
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
                const SizedBox(height: 40),
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: OrientColors.orange),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
