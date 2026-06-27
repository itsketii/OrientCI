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
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _etablissementCtrl = TextEditingController();
  final _circonscriptionCtrl = TextEditingController();
  final _specialiteCtrl = TextEditingController();
  final _zoneCtrl = TextEditingController();
  final _pinFocus = FocusNode();

  @override
  void dispose() {
    _matriculeCtrl.dispose();
    _pinCtrl.dispose();
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _etablissementCtrl.dispose();
    _circonscriptionCtrl.dispose();
    _specialiteCtrl.dispose();
    _zoneCtrl.dispose();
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

  Future<void> _onRegister(AuthViewModel vm) async {
    final ok = await vm.register(_pinCtrl.text);
    if (ok && mounted) context.go('/dossier');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, vm, _) => Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: _Header()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ModeSwitch(vm: vm),
                      const SizedBox(height: 18),
                      if (vm.mode == AuthMode.login)
                        _LoginForm(
                          vm: vm,
                          matriculeCtrl: _matriculeCtrl,
                          pinCtrl: _pinCtrl,
                          pinFocus: _pinFocus,
                          onContinue: () => _onContinue(vm),
                          onLogin: () => _onLogin(vm),
                        )
                      else
                        _RegisterForm(
                          vm: vm,
                          matriculeCtrl: _matriculeCtrl,
                          pinCtrl: _pinCtrl,
                          nomCtrl: _nomCtrl,
                          prenomCtrl: _prenomCtrl,
                          etablissementCtrl: _etablissementCtrl,
                          circonscriptionCtrl: _circonscriptionCtrl,
                          specialiteCtrl: _specialiteCtrl,
                          zoneCtrl: _zoneCtrl,
                          onRegister: () => _onRegister(vm),
                        ),
                      if (vm.globalError != null) ...[
                        const SizedBox(height: 10),
                        _ErrorText(vm.globalError!),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed:
                              vm.loading ? null : () => context.go('/visitor'),
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          label: const Text('Continuer en visiteur'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: vm.loading
                              ? null
                              : () => context.go('/signalement'),
                          icon: const Icon(Icons.shield_outlined, size: 18),
                          label: const Text('Signalement anonyme'),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const _DemoHint(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  final AuthViewModel vm;
  const _ModeSwitch({required this.vm});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AuthMode>(
      segments: const [
        ButtonSegment(
          value: AuthMode.login,
          icon: Icon(Icons.login, size: 18),
          label: Text('Connexion'),
        ),
        ButtonSegment(
          value: AuthMode.register,
          icon: Icon(Icons.person_add_alt_1, size: 18),
          label: Text('Inscription'),
        ),
      ],
      selected: {vm.mode},
      onSelectionChanged: vm.loading ? null : (s) => vm.setMode(s.first),
      showSelectedIcon: false,
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : OrientColors.navy,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? OrientColors.navy
              : Colors.white,
        ),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  final AuthViewModel vm;
  final TextEditingController matriculeCtrl;
  final TextEditingController pinCtrl;
  final FocusNode pinFocus;
  final VoidCallback onContinue;
  final VoidCallback onLogin;

  const _LoginForm({
    required this.vm,
    required this.matriculeCtrl,
    required this.pinCtrl,
    required this.pinFocus,
    required this.onContinue,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: matriculeCtrl,
          enabled: vm.step == AuthStep.matricule && !vm.loading,
          textCapitalization: TextCapitalization.characters,
          onChanged: vm.setMatricule,
          decoration: InputDecoration(
            labelText: 'Matricule',
            hintText: 'Ex : ENS001',
            prefixIcon: const Icon(Icons.badge_outlined),
            errorText: vm.matriculeError,
          ),
        ),
        if (vm.step == AuthStep.pin) ...[
          const SizedBox(height: 12),
          TextField(
            controller: pinCtrl,
            focusNode: pinFocus,
            enabled: !vm.loading,
            keyboardType: TextInputType.number,
            maxLength: 6,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Code PIN',
              counterText: '',
              prefixIcon: const Icon(Icons.lock_outline),
              errorText: vm.pinError,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: vm.loading ? null : vm.backToMatricule,
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Changer de matricule'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: vm.loading
                ? null
                : (vm.step == AuthStep.matricule ? onContinue : onLogin),
            icon: vm.loading
                ? const SizedBox.shrink()
                : Icon(vm.step == AuthStep.matricule
                    ? Icons.arrow_forward
                    : Icons.login),
            label: vm.loading
                ? const _ButtonLoader()
                : Text(vm.step == AuthStep.matricule
                    ? 'Continuer'
                    : 'Se connecter'),
          ),
        ),
      ],
    );
  }
}

class _RegisterForm extends StatelessWidget {
  final AuthViewModel vm;
  final TextEditingController matriculeCtrl;
  final TextEditingController pinCtrl;
  final TextEditingController nomCtrl;
  final TextEditingController prenomCtrl;
  final TextEditingController etablissementCtrl;
  final TextEditingController circonscriptionCtrl;
  final TextEditingController specialiteCtrl;
  final TextEditingController zoneCtrl;
  final VoidCallback onRegister;

  const _RegisterForm({
    required this.vm,
    required this.matriculeCtrl,
    required this.pinCtrl,
    required this.nomCtrl,
    required this.prenomCtrl,
    required this.etablissementCtrl,
    required this.circonscriptionCtrl,
    required this.specialiteCtrl,
    required this.zoneCtrl,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final isTeacher = vm.role == 'enseignant';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: nomCtrl,
                enabled: !vm.loading,
                textCapitalization: TextCapitalization.words,
                onChanged: vm.setNom,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: prenomCtrl,
                enabled: !vm.loading,
                textCapitalization: TextCapitalization.words,
                onChanged: vm.setPrenom,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: matriculeCtrl,
          enabled: !vm.loading,
          textCapitalization: TextCapitalization.characters,
          onChanged: vm.setMatricule,
          decoration: InputDecoration(
            labelText: 'Matricule professionnel',
            hintText: 'Ex : ENS2450',
            prefixIcon: const Icon(Icons.badge_outlined),
            errorText: vm.matriculeError,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: pinCtrl,
          enabled: !vm.loading,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Créer un PIN à 6 chiffres',
            counterText: '',
            prefixIcon: const Icon(Icons.lock_outline),
            errorText: vm.pinError,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: vm.role,
          decoration: const InputDecoration(
            labelText: 'Profil',
            prefixIcon: Icon(Icons.admin_panel_settings_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'enseignant', child: Text('Enseignant')),
            DropdownMenuItem(
              value: 'directeur_ecole',
              child: Text("Directeur d'école"),
            ),
            DropdownMenuItem(value: 'iepp_drena', child: Text('IEPP / DRENA')),
            DropdownMenuItem(
                value: 'auditeur_habg', child: Text('Auditeur HABG')),
          ],
          onChanged: vm.loading ? null : (v) => vm.setRole(v ?? vm.role),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: etablissementCtrl,
          enabled: !vm.loading,
          textCapitalization: TextCapitalization.words,
          onChanged: vm.setEtablissement,
          decoration: const InputDecoration(
            labelText: 'Établissement',
            prefixIcon: Icon(Icons.school_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: circonscriptionCtrl,
          enabled: !vm.loading,
          textCapitalization: TextCapitalization.words,
          onChanged: vm.setCirconscription,
          decoration: const InputDecoration(
            labelText: 'Circonscription / région',
            prefixIcon: Icon(Icons.map_outlined),
          ),
        ),
        if (isTeacher) ...[
          const SizedBox(height: 16),
          const Text(
            'Dossier de mobilité',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: OrientColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: specialiteCtrl,
            enabled: !vm.loading,
            textCapitalization: TextCapitalization.sentences,
            onChanged: vm.setSpecialite,
            decoration: const InputDecoration(
              labelText: 'Spécialité',
              hintText: 'Ex : Mathématiques',
              prefixIcon: Icon(Icons.menu_book_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: zoneCtrl,
            enabled: !vm.loading,
            textCapitalization: TextCapitalization.words,
            onChanged: vm.setZoneSouhaitee,
            decoration: const InputDecoration(
              labelText: 'Zone souhaitée',
              hintText: 'Ex : Abidjan',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.timeline, size: 18, color: OrientColors.navy),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ancienneté : ${vm.ancienneteAnnees} an(s)',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          Slider(
            value: vm.ancienneteAnnees.toDouble(),
            min: 0,
            max: 45,
            divisions: 45,
            label: '${vm.ancienneteAnnees}',
            onChanged:
                vm.loading ? null : (v) => vm.setAncienneteAnnees(v.round()),
          ),
        ],
        if (vm.formError != null) ...[
          const SizedBox(height: 8),
          _ErrorText(vm.formError!),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: vm.loading ? null : onRegister,
            icon: vm.loading
                ? const SizedBox.shrink()
                : const Icon(Icons.person_add_alt_1),
            label:
                vm.loading ? const _ButtonLoader() : const Text("S'inscrire"),
          ),
        ),
      ],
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
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 62,
            errorBuilder: (_, __, ___) => const Row(
              children: [
                Icon(Icons.explore, color: OrientColors.orange, size: 24),
                SizedBox(width: 8),
                Text(
                  'ORIENTCI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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
          Text(
            'Comptes de démonstration - PIN : 123456',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2C3E8C),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'ENS001 (enseignant) · DIR001 (directeur)\n'
            'IEP001 (IEPP/DRENA) · AUD001 (auditeur HABG)\n'
            'ADM001 (administrateur)',
            style: TextStyle(fontSize: 11, color: Color(0xFF5A6585)),
          ),
        ],
      ),
    );
  }
}

class _ButtonLoader extends StatelessWidget {
  const _ButtonLoader();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 18,
      width: 18,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
    );
  }
}

class _ErrorText extends StatelessWidget {
  final String text;
  const _ErrorText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: OrientColors.danger, fontSize: 12),
    );
  }
}
