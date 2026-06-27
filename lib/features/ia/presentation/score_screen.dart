import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/score_ia.dart';
import '../viewmodel/score_view_model.dart';

class ScoreScreen extends StatefulWidget {
  final String posteId;
  const ScoreScreen({super.key, required this.posteId});
  @override
  State<ScoreScreen> createState() => _ScoreScreenState();
}

class _ScoreScreenState extends State<ScoreScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScoreViewModel>().loadScore(widget.posteId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ScoreViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: AppBar(title: const Text('Recommandation IA')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _buildBody(context, vm),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ScoreViewModel vm) {
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(vm.error!,
                style: const TextStyle(color: OrientColors.danger)),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => vm.loadScore(widget.posteId),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    if (vm.score == null) return const SizedBox.shrink();
    return _ScoreContent(score: vm.score!);
  }
}

class _ScoreContent extends StatelessWidget {
  final ScoreIA score;
  const _ScoreContent({required this.score});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '${score.totalScore}',
              style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0B4F3D)),
            ),
            const Text('/100',
                style: TextStyle(
                    fontSize: 14, color: OrientColors.textSecondary)),
          ],
        ),
        const Text('Score de compatibilité',
            style: TextStyle(
                fontSize: 12, color: OrientColors.textSecondary)),
        const SizedBox(height: 18),
        ...score.criteres.map((c) => _CriterionRow(criterion: c)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F1FB),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            score.explication,
            style: const TextStyle(fontSize: 12, color: Color(0xFF0C447C)),
          ),
        ),
      ],
    );
  }
}

class _CriterionRow extends StatelessWidget {
  final ScoreCriterion criterion;
  const _CriterionRow({required this.criterion});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            criterion.isPositive
                ? Icons.check_circle_outline
                : Icons.remove_circle_outline,
            size: 16,
            color: criterion.isPositive
                ? OrientColors.success
                : OrientColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Text(criterion.label,
                  style: const TextStyle(fontSize: 13))),
          Text(criterion.formattedPoints,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
