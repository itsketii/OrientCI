import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/firebase/firebase_service.dart';
import '../../core/utils/result.dart';
import '../../domain/models/score_ia.dart';

/// Sans Cloud Functions (plan Spark), le calcul du score revient côté
/// client. Honnêteté sur le compromis : ce n'est plus une source de
/// vérité unique infalsifiable côté serveur — un utilisateur très
/// motivé pourrait patcher l'app pour falsifier l'affichage de son
/// propre score. Mais ça ne change rien à la sécurité réelle des
/// données : les règles Firestore restent les seules à décider quel
/// poste est lisible, et la déclaration/validation des postes reste
/// strictement contrôlée côté serveur (firestore.rules). Seul l'
/// "affichage" du score recalculé perd sa garantie serveur.
class ScoreRepository {
  final _db = FirebaseFirestore.instance;

  Future<Result<ScoreIA, String>> fetchScore(String posteId) async {
    try {
      final dossier = await _fetchOwnDossier();
      if (dossier == null) return const Err('Dossier introuvable.');

      final posteDoc = await _db.collection('postes_vacants').doc(posteId).get();
      if (!posteDoc.exists) return const Err('Poste introuvable.');

      return Ok(_calculer(dossier, {...posteDoc.data()!, 'id': posteDoc.id}));
    } catch (e) {
      return Err('Erreur de calcul : ${e.toString()}');
    }
  }

  Future<Result<List<ScoreIA>, String>> fetchRecommendations() async {
    try {
      final dossier = await _fetchOwnDossier();
      if (dossier == null) return const Err('Dossier introuvable.');

      final postesSnap = await _db
          .collection('postes_vacants')
          .where('statut_validation', isEqualTo: 'valide')
          .get();

      final scores = postesSnap.docs
          .map((d) => _calculer(dossier, {...d.data(), 'id': d.id}))
          .toList()
        ..sort((a, b) => b.totalScore.compareTo(a.totalScore));

      return Ok(scores);
    } catch (e) {
      return Err('Erreur : ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>?> _fetchOwnDossier() async {
    final uid = FirebaseService.currentUid;
    if (uid == null) return null;
    final snap = await _db
        .collection('dossiers')
        .where('enseignant_id', isEqualTo: uid)
        .orderBy('created_at', descending: true)
        .limit(1)
        .get();
    return snap.docs.isEmpty ? null : snap.docs.first.data();
  }

  ScoreIA _calculer(Map<String, dynamic> dossier, Map<String, dynamic> poste) {
    final criteres = <ScoreCriterion>[];
    var total = 0;

    final specialite = _norm(dossier['specialite'] as String? ?? '');
    final matiere = _norm(poste['matiere'] as String? ?? '');
    final specialiteMatch = specialite.isNotEmpty && matiere.isNotEmpty &&
        (specialite.contains(matiere) || matiere.contains(specialite));
    if (specialiteMatch) {
      criteres.add(const ScoreCriterion(label: 'Spécialité correspondante', points: 40));
      total += 40;
    } else {
      criteres.add(const ScoreCriterion(label: 'Spécialité non correspondante', points: -10));
      total -= 10;
    }

    final zone = _norm(dossier['zone_souhaitee'] as String? ?? '');
    final region = _norm(poste['region'] as String? ?? '');
    final zoneMatch = zone.isNotEmpty && region.isNotEmpty &&
        (zone.contains(region) || region.contains(zone));
    if (zoneMatch) {
      criteres.add(const ScoreCriterion(label: 'Zone souhaitée correspondante', points: 30));
      total += 30;
    } else {
      criteres.add(const ScoreCriterion(label: 'Zone différente de la demande', points: 0));
    }

    final anciennete = (dossier['anciennete_annees'] as int?) ?? 0;
    final anciennetePts = (anciennete * 3).clamp(0, 15);
    if (anciennetePts > 0) {
      criteres.add(ScoreCriterion(
        label: '$anciennete an${anciennete > 1 ? 's' : ''} de service',
        points: anciennetePts,
      ));
      total += anciennetePts;
    }

    final urgence = poste['urgence'] as String? ?? 'moyen';
    final (urgencePts, urgenceLabel) = switch (urgence) {
      'critique' => (10, 'Poste en urgence critique'),
      'urgent' => (5, 'Poste urgent'),
      'faible' => (-5, "Taux d'encadrement suffisant sur la zone"),
      _ => (0, ''),
    };
    if (urgencePts != 0) {
      criteres.add(ScoreCriterion(label: urgenceLabel, points: urgencePts));
      total += urgencePts;
    }

    final score = total.clamp(0, 100);
    return ScoreIA(
      posteId: poste['id'] as String,
      matiere: poste['matiere'] as String?,
      region: poste['region'] as String?,
      urgence: poste['urgence'] as String?,
      totalScore: score,
      criteres: criteres,
      explication: _explication(score, specialiteMatch, zoneMatch),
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
