import '../../core/network/supabase_client.dart';
import '../../core/utils/result.dart';
import '../../data/local/database_helper.dart';
import '../../domain/models/score_ia.dart';

class ScoreRepository {
  /// Calcule le score de compatibilité enseignant ↔ poste entièrement en
  /// local (lecture SQLite). Aucun serveur requis.
  ///
  /// Critères (total possible ≈ 95 pts, clampé à 100) :
  ///   +40  spécialité correspond à la matière du poste
  ///   -10  spécialité non correspondante
  ///   +30  zone souhaitée = région du poste
  ///   0‒15 ancienneté (3 pts / an, max 15 pts)
  ///   +10  urgence critique / +5 urgent / 0 moyen / -5 faible
  Future<Result<ScoreIA, String>> fetchScore(String posteId) async {
    try {
      final userId = SupabaseService.currentUserId;
      if (userId == null) return const Err('Utilisateur non authentifié.');

      final db = await DatabaseHelper.instance();

      final posteRows = await db.query(
        'postes_vacants',
        where: 'id = ?',
        whereArgs: [posteId],
        limit: 1,
      );
      if (posteRows.isEmpty) return const Err('Poste introuvable.');

      final dossierRows = await db.query(
        'dossiers',
        where: 'enseignant_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
        limit: 1,
      );
      if (dossierRows.isEmpty) return const Err('Dossier introuvable.');

      return Ok(_calculer(dossierRows.first, posteRows.first));
    } catch (e) {
      return Err('Erreur de calcul : ${e.toString()}');
    }
  }

  ScoreIA _calculer(
    Map<String, dynamic> dossier,
    Map<String, dynamic> poste,
  ) {
    final criteres = <ScoreCriterion>[];
    var total = 0;

    // ── Critère 1 : Spécialité ↔ Matière ──────────────────────────────────
    final specialite = _norm(dossier['specialite'] as String? ?? '');
    final matiere = _norm(poste['matiere'] as String? ?? '');
    final specialiteMatch = specialite.isNotEmpty &&
        matiere.isNotEmpty &&
        (specialite.contains(matiere) || matiere.contains(specialite));

    if (specialiteMatch) {
      criteres.add(const ScoreCriterion(label: 'Spécialité correspondante', points: 40));
      total += 40;
    } else {
      criteres.add(const ScoreCriterion(label: 'Spécialité non correspondante', points: -10));
      total -= 10;
    }

    // ── Critère 2 : Zone souhaitée ↔ Région du poste ──────────────────────
    final zone = _norm(dossier['zone_souhaitee'] as String? ?? '');
    final region = _norm(poste['region'] as String? ?? '');
    final zoneMatch = zone.isNotEmpty &&
        region.isNotEmpty &&
        (zone.contains(region) || region.contains(zone));

    if (zoneMatch) {
      criteres.add(const ScoreCriterion(label: 'Zone souhaitée correspondante', points: 30));
      total += 30;
    } else {
      criteres.add(const ScoreCriterion(label: 'Zone différente de la demande', points: 0));
    }

    // ── Critère 3 : Ancienneté (3 pts/an, max 15) ─────────────────────────
    final anciennete = (dossier['anciennete_annees'] as int?) ?? 0;
    final anciennetePts = (anciennete * 3).clamp(0, 15);
    if (anciennetePts > 0) {
      criteres.add(ScoreCriterion(
        label: '$anciennete an${anciennete > 1 ? 's' : ''} de service',
        points: anciennetePts,
      ));
      total += anciennetePts;
    }

    // ── Critère 4 : Urgence du poste ──────────────────────────────────────
    final urgence = poste['urgence'] as String? ?? 'moyen';
    final (urgencePts, urgenceLabel) = switch (urgence) {
      'critique' => (10, 'Poste en urgence critique'),
      'urgent'   => (5,  'Poste urgent'),
      'faible'   => (-5, "Taux d'encadrement suffisant sur la zone"),
      _          => (0,  ''),
    };
    if (urgencePts != 0) {
      criteres.add(ScoreCriterion(label: urgenceLabel, points: urgencePts));
      total += urgencePts;
    }

    final score = total.clamp(0, 100);
    final explication = _explication(score, specialiteMatch, zoneMatch);

    return ScoreIA(
      posteId: poste['id'] as String,
      totalScore: score,
      criteres: criteres,
      explication: explication,
      calculatedAt: DateTime.now(),
    );
  }

  String _explication(int score, bool specialiteMatch, bool zoneMatch) {
    if (score >= 80) {
      return 'Profil très compatible : spécialité et zone correspondent. '
          'Ce poste vous est fortement recommandé.';
    }
    if (score >= 50) {
      if (!zoneMatch) {
        return 'Profil partiellement compatible. La zone du poste diffère de '
            'votre demande initiale, mais la spécialité correspond.';
      }
      return 'Profil partiellement compatible. Certains critères ne '
          'correspondent pas à votre demande initiale.';
    }
    if (!specialiteMatch) {
      return "Faible compatibilité : la matière du poste ne correspond pas à "
          "votre spécialité. D'autres postes pourraient mieux vous convenir.";
    }
    return "Compatibilité modérée. Consultez d'autres postes disponibles pour "
        'comparer les scores.';
  }

  String _norm(String s) => s.trim().toLowerCase();
}
