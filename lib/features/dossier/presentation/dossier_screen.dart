import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../domain/models/dossier.dart';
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
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return Scaffold(
          appBar: GradientAppBar(
            title: 'Mon dossier',
            subtitle: 'Espace enseignant',
            actions: [
              IconButton(
                icon: const Icon(Icons.person_outline, color: Colors.white, size: 20),
                onPressed: () => context.push('/profil'),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white, size: 20),
                onPressed: () async {
                  await FirebaseService.signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
          body: RefreshIndicator(onRefresh: vm.loadDossier, child: _DossierBody(vm: vm)),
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
                'Synchronisation suspendue — contactez le support.',
          ),
        if (vm.error != null) _AlertBanner(message: vm.error!),
        if (vm.dossier != null) ...[
          _StatusCard(dossier: vm.dossier!),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _QuickTile(
                  icon: Icons.auto_awesome_outlined,
                  label: 'Mes recommandations',
                  onTap: () => context.push('/recommandations'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickTile(
                  icon: Icons.map_outlined,
                  label: 'Postes vacants',
                  onTap: () => context.push('/postes'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Historique — immuable',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: OrientColors.textPrimary),
          ),
          const SizedBox(height: 12),
          if (vm.dossier!.historique.isNotEmpty)
            ...vm.dossier!.historique.asMap().entries.map((e) => _ChainNode(
                  label: e.value.label,
                  date: _fmt(e.value.date),
                  isLast: e.key == vm.dossier!.historique.length - 1,
                ))
          else
            _ChainNode(label: 'Dossier soumis', date: _fmt(vm.dossier!.createdAt), isLast: true),
        ] else if (!vm.loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('Aucun dossier trouvé.', style: TextStyle(color: OrientColors.textSecondary)),
            ),
          ),
      ],
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _StatusCard extends StatelessWidget {
  final Dossier dossier;
  const _StatusCard({required this.dossier});

  @override
  Widget build(BuildContext context) {
    final isActive = dossier.isActive;
    final color = isActive ? OrientColors.success : OrientColors.warning;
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
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(isActive ? Icons.verified_outlined : Icons.hourglass_top, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dossier.statutLabel, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: color)),
              const SizedBox(height: 2),
              Text(dossier.reference,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: OrientColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: OrientColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: OrientColors.border, width: 0.6),
        ),
        child: Column(
          children: [
            Icon(icon, color: OrientColors.navy, size: 22),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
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
      decoration: BoxDecoration(color: const Color(0xFFFCEBEB), borderRadius: BorderRadius.circular(10)),
      child: Text(message, style: const TextStyle(color: OrientColors.danger, fontSize: 12)),
    );
  }
}

class _ChainNode extends StatelessWidget {
  final String label;
  final String date;
  final bool isLast;
  const _ChainNode({required this.label, required this.date, this.isLast = false});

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
                decoration: const BoxDecoration(color: OrientColors.navy, shape: BoxShape.circle),
                child: const Icon(Icons.link, size: 10, color: Colors.white),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: OrientColors.border)),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                Text(date, style: const TextStyle(fontSize: 11, color: OrientColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
