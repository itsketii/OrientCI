import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodel/auth_view_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _matriculeCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _pinFocus = FocusNode();

  @override
  void dispose() {
    _matriculeCtrl.dispose();
    _pinCtrl.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  Future<void> _onContinue(AuthViewModel vm) async {
    final ok = await vm.continueToPin();
    if (ok && mounted) {
      _pinCtrl.clear();
      _pinFocus.requestFocus();
    }
  }

  Future<void> _onLogin(AuthViewModel vm) async {
    final ok = await vm.login(_pinCtrl.text);
    if (ok && mounted) context.go('/dossier');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, vm, _) => Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Header(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _matriculeCtrl,
                      enabled: vm.step == AuthStep.matricule && !vm.loading,
                      textCapitalization: TextCapitalization.characters,
                      onChanged: vm.setMatricule,
                      decoration: InputDecoration(
                        labelText: 'Matricule',
                        hintText: 'Ex : ENS001',
                        errorText: vm.matriculeError,
                      ),
                    ),
                    if (vm.step == AuthStep.pin) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pinCtrl,
                        focusNode: _pinFocus,
                        enabled: !vm.loading,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Code PIN (6 chiffres)',
                          counterText: '',
                          errorText: vm.pinError,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: vm.loading ? null : vm.backToMatricule,
                        style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                        child: const Text('← Changer de matricule',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ],
                    if (vm.globalError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        vm.globalError!,
                        style: const TextStyle(
                            color: OrientColors.danger, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: vm.loading
                            ? null
                            : () => vm.step == AuthStep.matricule
                                ? _onContinue(vm)
                                : _onLogin(vm),
                        child: vm.loading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(vm.step == AuthStep.matricule
                                ? 'Continuer'
                                : 'Se connecter'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/signalement'),
                        icon: const Icon(Icons.shield_outlined, size: 18),
                        label: const Text('Signaler sans connexion'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _DemoHint(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: OrientColors.navy,
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 64,
            errorBuilder: (_, __, ___) => const Row(
              children: [
                Icon(Icons.explore, color: OrientColors.orange, size: 22),
                SizedBox(width: 8),
                Text(
                  'ORIENTCI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Chaque affectation, tracée et juste.',
            style: TextStyle(color: Color(0xFFB7C0E6), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _DemoHint extends StatelessWidget {
  const _DemoHint();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCDD4F0)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Comptes de démonstration — PIN : 123456',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E8C))),
          SizedBox(height: 4),
          Text(
            'ENS001 (enseignant)  ·  DIR001 (directeur)\n'
            'IEP001 (IEPP/DRENA)  ·  AUD001 (auditeur HABG)\n'
            'ADM001 (administrateur)',
            style: TextStyle(fontSize: 11, color: Color(0xFF5A6585)),
          ),
        ],
      ),
    );
  }
}
