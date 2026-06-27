import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/network/supabase_client.dart';
import '../features/admin/presentation/admin_dashboard_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/dossier/presentation/dossier_screen.dart';
import '../features/ia/presentation/score_screen.dart';
import '../features/postes/presentation/postes_screen.dart';
import '../features/signalement/presentation/signalement_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/visitor/presentation/visitor_screen.dart';
import 'role.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final loggedIn = SupabaseService.isLoggedIn;
    final loc = state.matchedLocation;

    // Pages publiques accessibles sans session.
    if (loc == '/splash' ||
        loc == '/visitor' ||
        loc == '/signalement' ||
        loc == '/postes') {
      return null;
    }

    if (!loggedIn && loc != '/login') return '/login';
    if (loggedIn && loc == '/login') return '/dossier';

    // RBAC côté client — la vraie barrière reste le SQLite avec RLS applicatif
    final role = OrientRoleX.fromString(SupabaseService.currentRole);
    if (loc == '/admin' && !role.canViewAdminDashboard) return '/dossier';

    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/visitor', builder: (_, __) => const VisitorScreen()),
    GoRoute(path: '/dossier', builder: (_, __) => const DossierScreen()),
    GoRoute(
      path: '/ia-score/:posteId',
      builder: (_, state) {
        final role = OrientRoleX.fromString(SupabaseService.currentRole);
        if (role != OrientRole.enseignant) return const _AccessDenied();
        return ScoreScreen(posteId: state.pathParameters['posteId']!);
      },
    ),
    GoRoute(
        path: '/signalement', builder: (_, __) => const SignalementScreen()),
    GoRoute(path: '/postes', builder: (_, __) => const PostesScreen()),
    GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
  ],
);

class _AccessDenied extends StatelessWidget {
  const _AccessDenied();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Accès refusé pour ce rôle.')),
    );
  }
}
