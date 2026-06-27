import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodel/register_view_model.dart';
import 'widgets/auth_header.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterViewModel>(
      builder: (context, vm, _) {
        if (vm.success) return _SuccessView(matricule: vm.matricule);

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(subtitle: 'Créer un compte enseignant'),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StepDots(total: 3, current: vm.step.index),
                        const SizedBox(height: 16),
                        if (vm.step == RegisterStep.identite) _IdentiteStep(vm: vm),
                        if (vm.step == RegisterStep.profil) _ProfilStep(vm: vm),
                        if (vm.step == RegisterStep.securite) _SecuriteStep(vm: vm),
                        if (vm.globalError != null) ...[
                          const SizedBox(height: 10),
                          Text(vm.globalError!,
                              style: const TextStyle(color: OrientColors.danger, fontSize: 12)),
                        ],
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            if (vm.step != RegisterStep.identite)
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: vm.loading ? null : vm.previousStep,
                                  child: const Text('Retour'),
                                ),
                              ),
                            if (vm.step != RegisterStep.identite) const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: vm.loading
                                    ? null
                                    : () => vm.step == RegisterStep.securite
                                        ? vm.submit()
                                        : vm.nextStep(),
                                child: vm.loading
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2, color: Colors.white),
                                      )
                                    : Text(vm.step == RegisterStep.securite
                                        ? 'Créer mon compte'
                                        : 'Continuer'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: () => context.go('/login'),
                            child: const Text('Déjà un compte ? Se connecter',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _IdentiteStep extends StatelessWidget {
  final RegisterViewModel vm;
  const _IdentiteStep({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Identité', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 14),
        TextField(
          textCapitalization: TextCapitalization.characters,
          onChanged: (v) => vm.update(matricule: v),
          decoration: InputDecoration(
            labelText: 'Matricule MENA',
            hintText: 'Ex : ENS00123',
            errorText: vm.matriculeError,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => vm.update(nom: v),
          decoration: InputDecoration(labelText: 'Nom', errorText: vm.nomError),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => vm.update(prenom: v),
          decoration: InputDecoration(labelText: 'Prénom', errorText: vm.prenomError),
        ),
      ],
    );
  }
}

class _ProfilStep extends StatelessWidget {
  final RegisterViewModel vm;
  const _ProfilStep({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Profil professionnel', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 4),
        const Text(
          'Ces informations alimentent directement le moteur IA de '
          'recommandation (spécialité, zone, ancienneté).',
          style: TextStyle(fontSize: 11, color: OrientColors.textSecondary),
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => vm.update(etablissement: v),
          decoration: InputDecoration(labelText: 'Établissement actuel', errorText: vm.etablissementError),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => vm.update(specialite: v),
          decoration: InputDecoration(
            labelText: 'Spécialité',
            hintText: 'Ex : Mathématiques',
            errorText: vm.specialiteError,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => vm.update(zoneSouhaitee: v),
          decoration: InputDecoration(
            labelText: 'Zone souhaitée',
            hintText: 'Ex : Abidjan',
            errorText: vm.zoneError,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          keyboardType: TextInputType.number,
          onChanged: (v) => vm.update(anciennete: v),
          decoration: InputDecoration(
            labelText: 'Ancienneté (années de service)',
            errorText: vm.ancienneteError,
          ),
        ),
      ],
    );
  }
}

class _SecuriteStep extends StatelessWidget {
  final RegisterViewModel vm;
  const _SecuriteStep({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Sécurité du compte', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 4),
        const Text(
          'Ce code PIN protège votre dossier. Il est stocké haché '
          '(SHA-256, jamais en clair) — même OrientCI ne peut pas le lire.',
          style: TextStyle(fontSize: 11, color: OrientColors.textSecondary),
        ),
        const SizedBox(height: 14),
        TextField(
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          onChanged: (v) => vm.update(pin: v),
          decoration: InputDecoration(
            labelText: 'Code PIN (6 chiffres)',
            counterText: '',
            errorText: vm.pinError,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          onChanged: (v) => vm.update(confirmPin: v),
          decoration: InputDecoration(
            labelText: 'Confirmer le code PIN',
            counterText: '',
            errorText: vm.confirmPinError,
          ),
        ),
      ],
    );
  }
}

class _SuccessView extends StatelessWidget {
  final String matricule;
  const _SuccessView({required this.matricule});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(color: Color(0xFFDCF3EC), shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Color(0xFF0B4F3D), size: 32),
              ),
              const SizedBox(height: 20),
              const Text('Compte créé', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(
                'Votre dossier a été initialisé avec le matricule $matricule. '
                'Vous pouvez maintenant vous connecter.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: OrientColors.textSecondary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Se connecter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
