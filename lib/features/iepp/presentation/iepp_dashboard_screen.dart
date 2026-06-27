import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/stat_card.dart';
import '../viewmodel/iepp_dashboard_view_model.dart';

class IeppDashboardScreen extends StatefulWidget {
  const IeppDashboardScreen({super.key});

  @override
  State<IeppDashboardScreen> createState() => _IeppDashboardScreenState();
}

class _IeppDashboardScreenState extends State<IeppDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<IeppDashboardViewModel>().load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<IeppDashboardViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: GradientAppBar(
          title: 'Tableau de bord IEPP',
          subtitle: FirebaseService.currentCirconscription ?? '',
          actions: [
            IconButton(
              tooltip: 'Profil',
              icon: const Icon(Icons.person_outline, color: Colors.white),
              onPressed: () => context.push('/profil'),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: vm.load,
          child: vm.loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (vm.error != null)
                      _ErrorBanner(message: vm.error!)
                    else ...[
                      _StatsRow(vm: vm),
                      const SizedBox(height: 20),
                    ],
                    _ValidationCard(enAttente: vm.enAttente),
                    const SizedBox(height: 12),
                    _AuditCard(),
                    const SizedBox(height: 12),
                    _TextesCard(),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final IeppDashboardViewModel vm;
  const _StatsRow({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            label: 'En attente',
            value: '${vm.enAttente}',
            icon: Icons.hourglass_empty,
            color: OrientColors.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            label: 'Validés',
            value: '${vm.valides}',
            icon: Icons.check_circle_outline,
            color: OrientColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            label: 'Rejetés',
            value: '${vm.rejetes}',
            icon: Icons.cancel_outlined,
            color: OrientColors.danger,
          ),
        ),
      ],
    );
  }
}

class _ValidationCard extends StatelessWidget {
  final int enAttente;
  const _ValidationCard({required this.enAttente});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push('/validation'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: OrientColors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.fact_check_outlined,
                    color: OrientColors.orange, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('File de validation',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(
                      enAttente == 0
                          ? 'Aucun poste en attente'
                          : '$enAttente poste${enAttente > 1 ? 's' : ''} à traiter',
                      style: const TextStyle(
                          fontSize: 12, color: OrientColors.textSecondary),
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
    );
  }
}

class _AuditCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push('/audit'),
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              _ActionIcon(icon: Icons.receipt_long_outlined, color: OrientColors.navy),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Journal d\'audit',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text('Consulter les 100 derniers événements',
                        style: TextStyle(
                            fontSize: 12, color: OrientColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: OrientColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push('/textes'),
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              _ActionIcon(icon: Icons.menu_book_outlined, color: OrientColors.navy),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Textes officiels',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text('Décrets, arrêtés et circulaires',
                        style: TextStyle(
                            fontSize: 12, color: OrientColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: OrientColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _ActionIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 26),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OrientColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: OrientColors.danger.withValues(alpha: 0.3)),
      ),
      child: Text(message,
          style:
              const TextStyle(color: OrientColors.danger, fontSize: 13)),
    );
  }
}
