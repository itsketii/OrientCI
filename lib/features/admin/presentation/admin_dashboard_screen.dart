import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/stat_card.dart';
import '../viewmodel/analytics_view_model.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: GradientAppBar(
          title: 'Tableau de bord analytique',
          subtitle: 'Vue d\'ensemble du système',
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
        body: vm.loading
            ? const Center(child: CircularProgressIndicator())
            : vm.error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(vm.error!, style: const TextStyle(color: OrientColors.danger)),
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: vm.load, child: const Text('Réessayer')),
                      ],
                    ),
                  )
                : RefreshIndicator(onRefresh: vm.load, child: _Body(vm: vm)),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final AnalyticsViewModel vm;
  const _Body({required this.vm});

  @override
  Widget build(BuildContext context) {
    final a = vm.analytics;
    if (a == null) return const SizedBox.shrink();
    final p = a.postesByStatut;
    final d = a.dossiersByStatut;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: StatCard(icon: Icons.school_outlined, value: '${a.nbEnseignants}', label: 'Enseignants', color: OrientColors.navy)),
            const SizedBox(width: 10),
            Expanded(child: StatCard(icon: Icons.fact_check_outlined, value: '${a.tauxValidation}%', label: 'Taux validation', color: OrientColors.success)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: StatCard(icon: Icons.hourglass_empty, value: '${p['en_attente'] ?? 0}', label: 'Postes en attente', color: OrientColors.warning)),
            const SizedBox(width: 10),
            Expanded(child: StatCard(icon: Icons.history_edu_outlined, value: '${a.nbAuditLog}', label: "Lignes d'audit", color: OrientColors.orange)),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Postes vacants', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        _Bar(label: 'Validés', value: p['valide'] ?? 0, total: _sum(p), color: OrientColors.success),
        _Bar(label: 'En attente', value: p['en_attente'] ?? 0, total: _sum(p), color: OrientColors.warning),
        _Bar(label: 'Rejetés', value: p['rejete'] ?? 0, total: _sum(p), color: OrientColors.danger),
        const SizedBox(height: 24),
        const Text('Dossiers enseignants', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        _Bar(label: 'Effectifs', value: d['effective'] ?? 0, total: _sum(d), color: OrientColors.success),
        _Bar(label: 'Validés', value: d['validee'] ?? 0, total: _sum(d), color: OrientColors.navyLight),
        _Bar(label: 'En attente', value: d['en_attente'] ?? 0, total: _sum(d), color: OrientColors.warning),
        _Bar(label: 'Refusés', value: d['refusee'] ?? 0, total: _sum(d), color: OrientColors.danger),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => context.push('/audit'),
          icon: const Icon(Icons.list_alt, size: 18),
          label: const Text("Voir le journal d'audit détaillé"),
        ),
        const SizedBox(height: 10),
        if (FirebaseService.currentRole == 'administrateur')
          OutlinedButton.icon(
            onPressed: () => context.push('/provisionner'),
            icon: const Icon(Icons.person_add_alt, size: 18),
            label: const Text('Provisionner un compte institutionnel'),
          ),
      ],
    );
  }

  int _sum(Map<String, int> m) => m.values.fold(0, (a, b) => a + b) == 0 ? 1 : m.values.fold(0, (a, b) => a + b);
}

class _Bar extends StatelessWidget {
  final String label;
  final int value;
  final int total;
  final Color color;
  const _Bar({required this.label, required this.value, required this.total, required this.color});

  @override
  Widget build(BuildContext context) {
    final ratio = (value / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(fontSize: 12, color: OrientColors.textPrimary))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: OrientColors.border,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(width: 24, child: Text('$value', textAlign: TextAlign.right, style: const TextStyle(fontSize: 12, color: OrientColors.textSecondary))),
        ],
      ),
    );
  }
}
