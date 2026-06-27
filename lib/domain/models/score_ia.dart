class ScoreIA {
  final String posteId;
  final String? matiere;
  final String? region;
  final String? urgence;
  final int totalScore;
  final List<ScoreCriterion> criteres;
  final String explication;
  final DateTime calculatedAt;

  const ScoreIA({
    required this.posteId,
    this.matiere,
    this.region,
    this.urgence,
    required this.totalScore,
    required this.criteres,
    required this.explication,
    required this.calculatedAt,
  });
}

class ScoreCriterion {
  final String label;
  final int points;

  const ScoreCriterion({required this.label, required this.points});

  bool get isPositive => points >= 0;
  String get formattedPoints => points >= 0 ? '+$points pts' : '$points pts';
}
