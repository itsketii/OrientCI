import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/network/supabase_client.dart';
import 'core/theme/app_theme.dart';
import 'data/local/database_helper.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/dossier_repository.dart';
import 'data/repositories/poste_repository.dart';
import 'data/repositories/score_repository.dart';
import 'data/repositories/signalement_repository.dart';
import 'features/admin/viewmodel/admin_view_model.dart';
import 'features/auth/viewmodel/auth_view_model.dart';
import 'features/dossier/viewmodel/dossier_view_model.dart';
import 'features/ia/viewmodel/score_view_model.dart';
import 'features/postes/viewmodel/postes_view_model.dart';
import 'features/signalement/viewmodel/signalement_view_model.dart';
import 'routing/app_router.dart';

// Clé publique HABG injectée au build via --dart-define=HABG_PUBLIC_KEY=...
// Ne jamais coder une vraie clé RSA en dur dans le dépôt.
const _habgPublicKeyPem = String.fromEnvironment(
  'HABG_PUBLIC_KEY',
  defaultValue:
      '-----BEGIN PUBLIC KEY-----\nREMPLACER_PAR_LA_CLE_PUBLIQUE_HABG_REELLE\n-----END PUBLIC KEY-----',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restaure la session locale (Keystore Android / Keychain iOS)
  await SupabaseService.init();

  // Initialise la base SQLite chiffrée (crée + seed si première installation)
  await DatabaseHelper.instance();

  runApp(
    MultiProvider(
      providers: [
        // Repositories — sans état, instanciés une seule fois
        Provider(create: (_) => AuthRepository()),
        Provider(create: (_) => DossierRepository()),
        Provider(create: (_) => ScoreRepository()),
        Provider(
          create: (_) =>
              SignalementRepository(habgPublicKeyPem: _habgPublicKeyPem),
        ),
        Provider(create: (_) => PosteRepository()),

        // ViewModels — ChangeNotifier, consomment leurs repositories
        ChangeNotifierProxyProvider<AuthRepository, AuthViewModel>(
          create: (ctx) => AuthViewModel(ctx.read<AuthRepository>()),
          update: (_, repo, prev) => prev ?? AuthViewModel(repo),
        ),
        ChangeNotifierProxyProvider<DossierRepository, DossierViewModel>(
          create: (ctx) => DossierViewModel(ctx.read<DossierRepository>()),
          update: (_, repo, prev) => prev ?? DossierViewModel(repo),
        ),
        ChangeNotifierProxyProvider<ScoreRepository, ScoreViewModel>(
          create: (ctx) => ScoreViewModel(ctx.read<ScoreRepository>()),
          update: (_, repo, prev) => prev ?? ScoreViewModel(repo),
        ),
        ChangeNotifierProxyProvider<SignalementRepository,
            SignalementViewModel>(
          create: (ctx) =>
              SignalementViewModel(ctx.read<SignalementRepository>()),
          update: (_, repo, prev) => prev ?? SignalementViewModel(repo),
        ),
        ChangeNotifierProxyProvider<PosteRepository, PostesViewModel>(
          create: (ctx) => PostesViewModel(ctx.read<PosteRepository>()),
          update: (_, repo, prev) => prev ?? PostesViewModel(repo),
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
