import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../routing/role.dart';
import '../viewmodel/auth_view_model.dart';
import 'widgets/auth_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _matriculeCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  bool _initStarted = false;

  @override
  void dispose() {
    _matriculeCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _onLogin(AuthViewModel vm) async {
    final ok = await vm.login(_pinCtrl.text);
    if (ok && mounted) context.go(OrientRoleX.fromString(FirebaseService.currentRole).homeRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, vm, _) {
        if (!_initStarted) {
          _initStarted = true;
          WidgetsBinding.instance.addPostFrameCallback((_) => vm.init());
        }

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: vm.mode == LoginMode.loading
                        ? const _LoadingSkeleton()
                        : _LoginForm(vm: vm, matriculeCtrl: _matriculeCtrl, pinCtrl: _pinCtrl, onLogin: _onLogin),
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

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 160,
      child: Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: OrientColors.navy),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  final AuthViewModel vm;
  final TextEditingController matriculeCtrl;
  final TextEditingController pinCtrl;
  final Future<void> Function(AuthViewModel) onLogin;

  const _LoginForm({
    required this.vm,
    required this.matriculeCtrl,
    required this.pinCtrl,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final pinOnly = vm.mode == LoginMode.pinOnly;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pinOnly) ...[
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: OrientColors.navy.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline, color: OrientColors.navy, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bon retour', style: TextStyle(fontSize: 12, color: OrientColors.textSecondary)),
                    Text(vm.boundMatricule ?? '',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ] else
          TextField(
            controller: matriculeCtrl,
            enabled: !vm.loading,
            textCapitalization: TextCapitalization.characters,
            onChanged: vm.setMatricule,
            decoration: InputDecoration(
              labelText: 'Matricule',
              hintText: 'Ex : ENS00123',
              errorText: vm.matriculeError,
            ),
          ),
        if (!pinOnly) const SizedBox(height: 12),
        TextField(
          controller: pinCtrl,
          autofocus: pinOnly,
          enabled: !vm.loading,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Code PIN',
            counterText: '',
            errorText: vm.pinError,
          ),
        ),
        if (vm.globalError != null) ...[
          const SizedBox(height: 8),
          Text(vm.globalError!, style: const TextStyle(color: OrientColors.danger, fontSize: 12)),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: vm.loading ? null : () => onLogin(vm),
            child: vm.loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(pinOnly ? 'Déverrouiller' : 'Se connecter'),
          ),
        ),
        const SizedBox(height: 14),
        if (pinOnly)
          Center(
            child: TextButton(
              onPressed: vm.loading ? null : vm.forgetDevice,
              child: const Text("Ce n'est pas vous ? Changer de compte",
                  style: TextStyle(fontSize: 12)),
            ),
          )
        else
          Center(
            child: TextButton(
              onPressed: () => context.go('/register'),
              child: const Text('Pas encore de compte ? Créer un compte',
                  style: TextStyle(fontSize: 12)),
            ),
          ),
      ],
    );
  }
}
