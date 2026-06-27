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
        Center(child: _ScoreGauge(score: score.totalScore)),
        const SizedBox(height: 6),
        const Center(
          child: Text('Score de compatibilité',
              style: TextStyle(fontSize: 12, color: OrientColors.textSecondary)),
        ),
        const SizedBox(height: 24),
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


class _ScoreGauge extends StatelessWidget {
  final int score;
  const _ScoreGauge({required this.score});

  Color get _color {
    if (score >= 80) return OrientColors.success;
    if (score >= 50) return OrientColors.warning;
    return OrientColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(132, 132),
            painter: _GaugePainter(progress: score / 100, color: _color),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: _color),
              ),
              const Text('/ 100', style: TextStyle(fontSize: 12, color: OrientColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color color;
  const _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;

    final track = Paint()
      ..color = OrientColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    const startAngle = -1.5708; // -90°, départ en haut
    final sweep = progress.clamp(0.0, 1.0) * 6.28319; // 2π
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
