import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../data/repositories/auth_repository.dart';
import '../viewmodel/profile_view_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: GradientAppBar(
          title: 'Profil & sécurité',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        body: vm.loading
            ? const Center(child: CircularProgressIndicator())
            : vm.error != null
                ? Center(child: Text(vm.error!, style: const TextStyle(color: OrientColors.danger)))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (vm.profile != null) _IdentityCard(profile: vm.profile!),
                      const SizedBox(height: 24),
                      const _SectionLabel('Sécurité'),
                      const SizedBox(height: 10),
                      _ChangePinCard(vm: vm),
                      const SizedBox(height: 12),
                      _BiometricTile(vm: vm),
                      const SizedBox(height: 24),
                      const _SectionLabel('Informations'),
                      const SizedBox(height: 10),
                      _NavTile(
                        icon: Icons.description_outlined,
                        label: 'Textes officiels',
                        onTap: () => context.push('/textes'),
                      ),
                      const SizedBox(height: 24),
                      _DangerZone(),
                    ],
                  ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: OrientColors.textPrimary));
}

class _IdentityCard extends StatelessWidget {
  final dynamic profile;
  const _IdentityCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OrientColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: OrientColors.border, width: 0.6),
        boxShadow: [BoxShadow(color: OrientColors.navy.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(color: OrientColors.navy, shape: BoxShape.circle),
            child: Center(
              child: Text(
                profile.nomComplet.isNotEmpty ? profile.nomComplet[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.nomComplet.isNotEmpty ? profile.nomComplet : profile.matricule,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(profile.roleLabel, style: const TextStyle(fontSize: 12, color: OrientColors.textSecondary)),
                if (profile.etablissement != null) ...[
                  const SizedBox(height: 2),
                  Text(profile.etablissement!, style: const TextStyle(fontSize: 11, color: OrientColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangePinCard extends StatefulWidget {
  final ProfileViewModel vm;
  const _ChangePinCard({required this.vm});
  @override
  State<_ChangePinCard> createState() => _ChangePinCardState();
}

class _ChangePinCardState extends State<_ChangePinCard> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, size: 18, color: OrientColors.navy),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Changer le code PIN', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: OrientColors.textSecondary),
                ],
              ),
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              TextField(controller: _current, obscureText: true, maxLength: 6, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'PIN actuel', counterText: '')),
              const SizedBox(height: 8),
              TextField(controller: _new, obscureText: true, maxLength: 6, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Nouveau PIN', counterText: '')),
              const SizedBox(height: 8),
              TextField(controller: _confirm, obscureText: true, maxLength: 6, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Confirmer le nouveau PIN', counterText: '')),
              if (vm.pinError != null) ...[
                const SizedBox(height: 6),
                Text(vm.pinError!, style: const TextStyle(color: OrientColors.danger, fontSize: 12)),
              ],
              if (vm.pinSuccess != null) ...[
                const SizedBox(height: 6),
                Text(vm.pinSuccess!, style: const TextStyle(color: OrientColors.success, fontSize: 12)),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: vm.changingPin
                      ? null
                      : () async {
                          final ok = await vm.changePin(_current.text, _new.text, _confirm.text);
                          if (ok) {
                            _current.clear();
                            _new.clear();
                            _confirm.clear();
                          }
                        },
                  child: vm.changingPin
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Valider'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BiometricTile extends StatelessWidget {
  final ProfileViewModel vm;
  const _BiometricTile({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        value: vm.biometricEnabled,
        onChanged: vm.toggleBiometric,
        activeThumbColor: OrientColors.orange,
        title: const Text('Verrou biométrique', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: const Text('Demander une confirmation biométrique pour ouvrir le dossier',
            style: TextStyle(fontSize: 11, color: OrientColors.textSecondary)),
        secondary: const Icon(Icons.fingerprint, color: OrientColors.navy),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _NavTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: OrientColors.navy),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        trailing: const Icon(Icons.chevron_right, size: 18, color: OrientColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}

class _DangerZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(side: const BorderSide(color: OrientColors.danger)),
          icon: const Icon(Icons.logout, color: OrientColors.danger, size: 18),
          label: const Text('Changer de compte sur cet appareil', style: TextStyle(color: OrientColors.danger)),
          onPressed: () async {
            await context.read<AuthRepository>().forgetDevice();
            await FirebaseService.signOut();
            if (context.mounted) context.go('/login');
          },
        ),
      ),
    );
  }
}
