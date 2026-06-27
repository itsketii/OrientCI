import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/network/supabase_client.dart';
import '../../../core/theme/app_theme.dart';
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
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mon dossier'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await SupabaseService.signOut();
                  if (mounted) context.go('/login');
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
          _AlertBanner(
            message: 'Anomalie détectée dans le journal local. '
                'Synchronisation suspendue — contactez le support.',
          ),
        if (vm.error != null) _AlertBanner(message: vm.error!),
        if (vm.dossier != null) ...[
          _StatusCard(dossier: vm.dossier!),
          const SizedBox(height: 20),
          const Text(
            'Historique — immuable',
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
            _ChainNode(label: 'Affectation effective', date: '—'),
            _ChainNode(label: 'Score IA calculé', date: '—'),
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
        ] else if (!vm.loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('Aucun dossier trouvé.',
                  style: TextStyle(color: OrientColors.textSecondary)),
            ),
          ),
      ],
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';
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
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dossier.statutLabel,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isActive
                    ? const Color(0xFF1D9E75)
                    : OrientColors.warning),
          ),
          const SizedBox(height: 2),
          Text(
            dossier.reference,
            style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Color(0xFF137A5E)),
          ),
        ],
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
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(message,
          style: const TextStyle(color: OrientColors.danger, fontSize: 12)),
    );
  }
}

class _ChainNode extends StatelessWidget {
  final String label;
  final String date;
  final bool isLast;
  const _ChainNode(
      {required this.label, required this.date, this.isLast = false});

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
                    color: OrientColors.navy, shape: BoxShape.circle),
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
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 13)),
                Text(date,
                    style: const TextStyle(
                        fontSize: 11, color: OrientColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
