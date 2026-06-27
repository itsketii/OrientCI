import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../domain/models/poste_vacant.dart';
import '../viewmodel/postes_view_model.dart';

class PostesScreen extends StatefulWidget {
  const PostesScreen({super.key});
  @override
  State<PostesScreen> createState() => _PostesScreenState();
}

class _PostesScreenState extends State<PostesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostesViewModel>().loadPostes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Postes vacants',
        subtitle: 'Validés par l\'IEPP/DRENA',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/dossier'),
        ),
      ),
      body: Consumer<PostesViewModel>(
        builder: (context, vm, _) {
          if (vm.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.error!, style: const TextStyle(color: OrientColors.danger)),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: vm.loadPostes, child: const Text('Réessayer')),
                ],
              ),
            );
          }
          if (vm.postes.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('Aucun poste vacant validé pour le moment.',
                    style: TextStyle(color: OrientColors.textSecondary)),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: vm.loadPostes,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.postes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _PosteCard(poste: vm.postes[i]),
            ),
          );
        },
      ),
    );
  }
}

class _PosteCard extends StatelessWidget {
  final PosteVacant poste;
  const _PosteCard({required this.poste});

  Color get _urgenceColor => switch (poste.urgence) {
        'critique' => OrientColors.danger,
        'urgent' => OrientColors.orange,
        'moyen' => OrientColors.warning,
        _ => OrientColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/ia-score/${poste.id}'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: OrientColors.navy.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.school_outlined, color: OrientColors.navy, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(poste.matiere, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(poste.region, style: const TextStyle(color: OrientColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _urgenceColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _urgenceColor.withValues(alpha: 0.4)),
                ),
                child: Text(poste.urgenceLabel,
                    style: TextStyle(color: _urgenceColor, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, size: 18, color: OrientColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
