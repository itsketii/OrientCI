class ScoreIA {
  final String posteId;
  final int totalScore;
  final List<ScoreCriterion> criteres;
  final String explication;
  final DateTime calculatedAt;

  const ScoreIA({
    required this.posteId,
    required this.totalScore,
    required this.criteres,
    required this.explication,
    required this.calculatedAt,
  });

  factory ScoreIA.fromJson(Map<String, dynamic> json) => ScoreIA(
        posteId: json['poste_id'] as String,
        totalScore: json['total_score'] as int,
        criteres: (json['criteres'] as List<dynamic>)
            .map((c) => ScoreCriterion.fromJson(c as Map<String, dynamic>))
            .toList(),
        explication: json['explication'] as String,
        calculatedAt: DateTime.parse(json['calculated_at'] as String),
      );
}

class ScoreCriterion {
  final String label;
  final int points;

  const ScoreCriterion({required this.label, required this.points});

  bool get isPositive => points >= 0;
  String get formattedPoints => points >= 0 ? '+$points pts' : '$points pts';

  factory ScoreCriterion.fromJson(Map<String, dynamic> json) => ScoreCriterion(
        label: json['label'] as String,
        points: json['points'] as int,
      );
}
