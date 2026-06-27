import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/firebase/firebase_service.dart';
import '../features/admin/presentation/admin_dashboard_screen.dart';
import '../features/admin/presentation/audit_log_screen.dart';
import '../features/admin/presentation/provision_staff_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/directeur/presentation/directeur_dashboard_screen.dart';
import '../features/dossier/presentation/dossier_screen.dart';
import '../features/ia/presentation/score_screen.dart';
import '../features/postes/presentation/postes_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/recommendations/presentation/recommendations_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/textes/presentation/textes_officiels_screen.dart';
import '../features/validation/presentation/validation_postes_screen.dart';
import 'role.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final loggedIn = FirebaseService.isLoggedIn;
    final loc = state.matchedLocation;
    final role = OrientRoleX.fromString(FirebaseService.currentRole);

    if (loc == '/splash' || loc == '/login' || loc == '/register') {
      if (loggedIn && (loc == '/login' || loc == '/register')) return role.homeRoute;
      return null;
    }

    if (!loggedIn) return '/login';

    // Pages communes à tous les rôles connectés.
    if (loc == '/profil' || loc == '/textes') return null;

    // Chaque espace est strictement réservé à son rôle.
    if ((loc == '/postes' || loc == '/recommandations') && role != OrientRole.enseignant) return role.homeRoute;
    if (loc == '/directeur' && !role.canDeclareVacancy) return role.homeRoute;
    if (loc == '/validation' && !role.canValidatePostes) return role.homeRoute;
    if ((loc == '/admin' || loc == '/audit') && !role.canViewAdminDashboard) return role.homeRoute;
    if (loc == '/dossier' && role != OrientRole.enseignant) return role.homeRoute;

    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),

    // Espace enseignant
    GoRoute(path: '/dossier', builder: (_, __) => const DossierScreen()),
    GoRoute(path: '/postes', builder: (_, __) => const PostesScreen()),
    GoRoute(path: '/recommandations', builder: (_, __) => const RecommendationsScreen()),
    GoRoute(
      path: '/ia-score/:posteId',
      builder: (_, state) {
        final role = OrientRoleX.fromString(FirebaseService.currentRole);
        if (role != OrientRole.enseignant) return const _AccessDenied();
        return ScoreScreen(posteId: state.pathParameters['posteId']!);
      },
    ),

    // Espace directeur d'école
    GoRoute(path: '/directeur', builder: (_, __) => const DirecteurDashboardScreen()),

    // Espace IEPP/DRENA
    GoRoute(path: '/validation', builder: (_, __) => const ValidationPostesScreen()),

    // Espace IEPP/DRENA, auditeur HABG, administrateur
    GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
    GoRoute(path: '/audit', builder: (_, __) => const AuditLogScreen()),
    GoRoute(
      path: '/provisionner',
      builder: (_, __) {
        final role = OrientRoleX.fromString(FirebaseService.currentRole);
        if (role != OrientRole.administrateur) return const _AccessDenied();
        return const ProvisionStaffScreen();
      },
    ),

    // Commun à tous les rôles connectés
    GoRoute(path: '/profil', builder: (_, __) => const ProfileScreen()),
    GoRoute(path: '/textes', builder: (_, __) => const TextesOfficielsScreen()),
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
