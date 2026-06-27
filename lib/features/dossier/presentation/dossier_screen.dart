import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/network/supabase_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/dossier.dart';
import '../../../routing/role.dart';
import '../viewmodel/dossier_view_model.dart';

class DossierScreen extends StatefulWidget {
  const DossierScreen({super.key});

  @override
  State<DossierScreen> createState() => _DossierScreenState();
}

class _DossierScreenState extends State<DossierScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<DossierViewModel>();
      final ok = await vm.requestBiometric();
      if (!ok && mounted) {
        context.go('/login');
        return;
      }
      vm.loadDossier();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DossierViewModel>(
      builder: (context, vm, _) {
        if (!vm.biometricPassed) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mon espace'),
            actions: [
              IconButton(
                tooltip: 'Se déconnecter',
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await SupabaseService.signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
          body: _DossierBody(vm: vm),
        );
      },
    );
  }
}

class _DossierBody extends StatelessWidget {
  final DossierViewModel vm;
  const _DossierBody({required this.vm});

  @override
  Widget build(BuildContext context) {
    if (vm.loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (vm.chainIntact == false)
          const _AlertBanner(
            message: 'Anomalie détectée dans le journal local. '
                'Synchronisation suspendue - contactez le support.',
          ),
        if (vm.error != null) _AlertBanner(message: vm.error!),
        const _RoleShortcuts(),
        const SizedBox(height: 16),
        if (vm.dossier != null) ...[
          _StatusCard(dossier: vm.dossier!),
          const SizedBox(height: 20),
          const Text(
            'Historique - immuable',
            style: TextStyle(fontSize: 12, color: OrientColors.textSecondary),
          ),
          const SizedBox(height: 10),
          if (vm.dossier!.historique.isNotEmpty)
            ...vm.dossier!.historique.asMap().entries.map((e) => _ChainNode(
                  label: e.value.label,
                  date: _fmt(e.value.date),
                  isLast: e.key == vm.dossier!.historique.length - 1,
                ))
          else ...[
            const _ChainNode(label: 'Affectation effective', date: '-'),
            const _ChainNode(label: 'Score IA calculé', date: '-'),
            _ChainNode(
              label: 'Dossier soumis',
              date: _fmt(vm.dossier!.createdAt),
              isLast: true,
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.push('/ia-score/${vm.dossier!.id}'),
            icon: const Icon(Icons.analytics_outlined, size: 18),
            label: const Text('Voir la recommandation IA'),
          ),
        ] else
          const _EmptyDossierState(),
      ],
    );
  }

  String _fmt(DateTime d) => '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _RoleShortcuts extends StatelessWidget {
  const _RoleShortcuts();

  @override
  Widget build(BuildContext context) {
    final role = OrientRoleX.fromString(SupabaseService.currentRole);
    final items = <Widget>[
      _ShortcutButton(
        icon: Icons.shield_outlined,
        label: 'Signalement',
        subtitle: 'Canal anonyme chiffré',
        onTap: () => context.push('/signalement'),
      ),
    ];

    if (role.canDeclareVacancy) {
      items.insert(
        0,
        _ShortcutButton(
          icon: Icons.add_business_outlined,
          label: 'Postes vacants',
          subtitle: 'Déclarer les besoins',
          onTap: () => context.push('/postes'),
        ),
      );
    }

    if (role.canViewAdminDashboard) {
      items.insert(
        0,
        _ShortcutButton(
          icon: Icons.verified_user_outlined,
          label: "Journal d'audit",
          subtitle: 'Contrôler la traçabilité',
          onTap: () => context.push('/admin'),
        ),
      );
    }

    return Wrap(spacing: 8, runSpacing: 8, children: items);
  }
}

class _ShortcutButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _ShortcutButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 520;

    return SizedBox(
      width:
          wide ? (MediaQuery.sizeOf(context).width - 48) / 2 : double.infinity,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: OrientColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: OrientColors.navy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: OrientColors.navy, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: OrientColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: OrientColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final Dossier dossier;
  const _StatusCard({required this.dossier});

  @override
  Widget build(BuildContext context) {
    final isActive = dossier.isActive;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFDCF3EC) : const Color(0xFFFFF4E0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dossier.statutLabel,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isActive ? const Color(0xFF1D9E75) : OrientColors.warning,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            dossier.reference,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: Color(0xFF137A5E),
            ),
          ),
          if (dossier.specialite != null || dossier.zoneSouhaitee != null) ...[
            const SizedBox(height: 10),
            Text(
              [
                if (dossier.specialite != null) dossier.specialite!,
                if (dossier.zoneSouhaitee != null) dossier.zoneSouhaitee!,
              ].join(' · '),
              style: const TextStyle(
                fontSize: 12,
                color: OrientColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyDossierState extends StatelessWidget {
  const _EmptyDossierState();

  @override
  Widget build(BuildContext context) {
    final role = OrientRoleX.fromString(SupabaseService.currentRole);
    final message = role == OrientRole.enseignant
        ? 'Aucun dossier trouvé.'
        : 'Votre profil donne accès aux modules de contrôle ci-dessus.';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: OrientColors.textSecondary),
        ),
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final String message;
  const _AlertBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEBEB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: const TextStyle(color: OrientColors.danger, fontSize: 12),
      ),
    );
  }
}

class _ChainNode extends StatelessWidget {
  final String label;
  final String date;
  final bool isLast;

  const _ChainNode({
    required this.label,
    required this.date,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: OrientColors.navy,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.link, size: 10, color: Colors.white),
              ),
              if (!isLast)
                Expanded(
                    child: Container(width: 2, color: OrientColors.border)),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 11,
                    color: OrientColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
