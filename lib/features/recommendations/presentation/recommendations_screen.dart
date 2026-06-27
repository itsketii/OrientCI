import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../domain/models/score_ia.dart';
import '../viewmodel/recommendations_view_model.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});
  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecommendationsViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RecommendationsViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: GradientAppBar(
          title: 'Mes recommandations IA',
          subtitle: 'Postes triés par compatibilité',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.go('/dossier'),
          ),
        ),
        body: _buildBody(vm),
      ),
    );
  }

  Widget _buildBody(RecommendationsViewModel vm) {
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.error!, textAlign: TextAlign.center, style: const TextStyle(color: OrientColors.danger)),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: vm.load, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }
    if (vm.recommendations.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Aucun poste validé disponible pour le moment.',
              style: TextStyle(color: OrientColors.textSecondary)),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: vm.recommendations.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _RecommendationCard(score: vm.recommendations[i], rank: i + 1),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final ScoreIA score;
  final int rank;
  const _RecommendationCard({required this.score, required this.rank});

  Color get _color {
    if (score.totalScore >= 80) return OrientColors.success;
    if (score.totalScore >= 50) return OrientColors.warning;
    return OrientColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/ia-score/${score.posteId}'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                width: 38,
                height: 38,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: score.totalScore / 100,
                      strokeWidth: 4,
                      backgroundColor: OrientColors.border,
                      valueColor: AlwaysStoppedAnimation(_color),
                    ),
                    Text('${score.totalScore}',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _color)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(score.matiere ?? 'Poste', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(score.region ?? '', style: const TextStyle(fontSize: 12, color: OrientColors.textSecondary)),
                  ],
                ),
              ),
              if (rank == 1)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: OrientColors.orange.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                  child: const Text('Meilleur match', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: OrientColors.orange)),
                ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 18, color: OrientColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
