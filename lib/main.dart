import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/firebase/firebase_options.dart';
import 'core/firebase/firebase_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/analytics_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/dossier_repository.dart';
import 'data/repositories/poste_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/score_repository.dart';
import 'data/repositories/textes_repository.dart';
import 'features/admin/viewmodel/admin_view_model.dart';
import 'features/admin/viewmodel/analytics_view_model.dart';
import 'features/auth/viewmodel/auth_view_model.dart';
import 'features/auth/viewmodel/register_view_model.dart';
import 'features/directeur/viewmodel/directeur_view_model.dart';
import 'features/dossier/viewmodel/dossier_view_model.dart';
import 'features/ia/viewmodel/score_view_model.dart';
import 'features/postes/viewmodel/postes_view_model.dart';
import 'features/profile/viewmodel/profile_view_model.dart';
import 'features/recommendations/viewmodel/recommendations_view_model.dart';
import 'features/textes/viewmodel/textes_view_model.dart';
import 'features/validation/viewmodel/validation_view_model.dart';
import 'routing/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseService.init();

  runApp(
    MultiProvider(
      providers: [
        // Repositories — sans état, instanciés une seule fois
        Provider(create: (_) => AuthRepository()),
        Provider(create: (_) => DossierRepository()),
        Provider(create: (_) => ScoreRepository()),
        Provider(create: (_) => PosteRepository()),
        Provider(create: (_) => ProfileRepository()),
        Provider(create: (_) => TextesRepository()),
        Provider(create: (_) => AnalyticsRepository()),

        // ViewModels — ChangeNotifier, consomment leurs repositories
        ChangeNotifierProxyProvider<AuthRepository, AuthViewModel>(
          create: (ctx) => AuthViewModel(ctx.read<AuthRepository>()),
          update: (_, repo, prev) => prev ?? AuthViewModel(repo),
        ),
        ChangeNotifierProxyProvider<AuthRepository, RegisterViewModel>(
          create: (ctx) => RegisterViewModel(ctx.read<AuthRepository>()),
          update: (_, repo, prev) => prev ?? RegisterViewModel(repo),
        ),
        ChangeNotifierProxyProvider<DossierRepository, DossierViewModel>(
          create: (ctx) => DossierViewModel(ctx.read<DossierRepository>()),
          update: (_, repo, prev) => prev ?? DossierViewModel(repo),
        ),
        ChangeNotifierProxyProvider<ScoreRepository, ScoreViewModel>(
          create: (ctx) => ScoreViewModel(ctx.read<ScoreRepository>()),
          update: (_, repo, prev) => prev ?? ScoreViewModel(repo),
        ),
        ChangeNotifierProxyProvider<ScoreRepository, RecommendationsViewModel>(
          create: (ctx) => RecommendationsViewModel(ctx.read<ScoreRepository>()),
          update: (_, repo, prev) => prev ?? RecommendationsViewModel(repo),
        ),
        ChangeNotifierProxyProvider<PosteRepository, PostesViewModel>(
          create: (ctx) => PostesViewModel(ctx.read<PosteRepository>()),
          update: (_, repo, prev) => prev ?? PostesViewModel(repo),
        ),
        ChangeNotifierProxyProvider<PosteRepository, DirecteurViewModel>(
          create: (ctx) => DirecteurViewModel(ctx.read<PosteRepository>()),
          update: (_, repo, prev) => prev ?? DirecteurViewModel(repo),
        ),
        ChangeNotifierProxyProvider<PosteRepository, ValidationViewModel>(
          create: (ctx) => ValidationViewModel(ctx.read<PosteRepository>()),
          update: (_, repo, prev) => prev ?? ValidationViewModel(repo),
        ),
        ChangeNotifierProxyProvider<ProfileRepository, ProfileViewModel>(
          create: (ctx) => ProfileViewModel(ctx.read<ProfileRepository>()),
          update: (_, repo, prev) => prev ?? ProfileViewModel(repo),
        ),
        ChangeNotifierProxyProvider<TextesRepository, TextesViewModel>(
          create: (ctx) => TextesViewModel(ctx.read<TextesRepository>()),
          update: (_, repo, prev) => prev ?? TextesViewModel(repo),
        ),
        ChangeNotifierProxyProvider<AnalyticsRepository, AnalyticsViewModel>(
          create: (ctx) => AnalyticsViewModel(ctx.read<AnalyticsRepository>()),
          update: (_, repo, prev) => prev ?? AnalyticsViewModel(repo),
        ),
        ChangeNotifierProvider(create: (_) => AdminViewModel()),
      ],
      child: const OrientCIApp(),
    ),
  );
}

class OrientCIApp extends StatelessWidget {
  const OrientCIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OrientCI',
      theme: AppTheme.light(),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
