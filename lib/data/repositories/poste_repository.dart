import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/firebase/audit_service.dart';
import '../../core/firebase/firebase_service.dart';
import '../../core/utils/result.dart';
import '../../domain/models/poste_vacant.dart';

class PosteRepository {
  final _db = FirebaseFirestore.instance;

  PosteVacant _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final data = d.data();
    return PosteVacant.fromJson({
      ...data,
      'id': d.id,
      'created_at': _iso(data['created_at']),
    });
  }

  /// Espace enseignant — uniquement les postes déjà validés par
  /// l'IEPP/DRENA. Un poste "en_attente" ou "rejete" ne doit jamais
  /// apparaître ici : c'est ce qui ferme la boucle du workflow.
  Future<Result<List<PosteVacant>, String>> fetchPostesValides() async {
    try {
      final snap = await _db
          .collection('postes_vacants')
          .where('statut_validation', isEqualTo: 'valide')
          .orderBy('created_at', descending: true)
          .get();
      return Ok(snap.docs.map(_fromDoc).toList());
    } catch (e) {
      return Err('Impossible de charger les postes : ${e.toString()}');
    }
  }

  /// Espace directeur — toutes ses propres déclarations, quel que soit
  /// leur statut, pour qu'il suive ce qui est en attente ou rejeté.
  Future<Result<List<PosteVacant>, String>> fetchPostesDeclaresPar(String matricule) async {
    try {
      final snap = await _db
          .collection('postes_vacants')
          .where('declare_par', isEqualTo: matricule)
          .orderBy('created_at', descending: true)
          .get();
      return Ok(snap.docs.map(_fromDoc).toList());
    } catch (e) {
      return Err('Impossible de charger vos déclarations : ${e.toString()}');
    }
  }

  /// Espace IEPP/DRENA — uniquement les postes en attente de SA
  /// circonscription. C'est la file de travail qui matérialise
  /// "Directeur → IEPP" dans le cahier des charges.
  Future<Result<List<PosteVacant>, String>> fetchFileValidation(String circonscription) async {
    try {
      final snap = await _db
          .collection('postes_vacants')
          .where('circonscription', isEqualTo: circonscription)
          .where('statut_validation', isEqualTo: 'en_attente')
          .orderBy('created_at')
          .get();
      return Ok(snap.docs.map(_fromDoc).toList());
    } catch (e) {
      return Err('Impossible de charger la file de validation : ${e.toString()}');
    }
  }

  /// Stats par statut pour une circonscription donnée (tableau de bord IEPP).
  Future<Result<Map<String, int>, String>> fetchStatsByCirconscription(
      String circonscription) async {
    try {
      final snap = await _db
          .collection('postes_vacants')
          .where('circonscription', isEqualTo: circonscription)
          .get();
      final stats = <String, int>{'en_attente': 0, 'valide': 0, 'rejete': 0};
      for (final d in snap.docs) {
        final s = (d.data()['statut_validation'] as String?) ?? 'en_attente';
        stats[s] = (stats[s] ?? 0) + 1;
      }
      return Ok(stats);
    } catch (e) {
      return Err('Impossible de charger les statistiques : ${e.toString()}');
    }
  }

  Future<Result<void, String>> declarerPoste(PosteVacant poste) async {
    try {
      final actor = FirebaseService.currentMatricule ?? 'inconnu';
      final circonscription = FirebaseService.currentCirconscription;
      await _db.collection('postes_vacants').add({
        'matiere': poste.matiere,
        'region': poste.region,
        'niveau': poste.niveau,
        'urgence': poste.urgence,
        'declare_par': actor,
        'circonscription': circonscription,
        'statut_validation': 'en_attente',
        'created_at': FieldValue.serverTimestamp(),
      });

      await AuditService.append(
        event: 'declaration_poste:${poste.matiere}/${poste.region}',
        actorRef: actor,
      );
      return const Ok(null);
    } catch (e) {
      return Err('Déclaration échouée : ${e.toString()}');
    }
  }

  /// Décision de l'IEPP/DRENA — la seule action qui fait passer un
  /// poste de "en_attente" à "valide" (visible des enseignants) ou
  /// "rejete" (visible seulement du directeur, avec le motif).
  Future<Result<void, String>> validerPoste({
    required String posteId,
    required bool approuve,
    String? commentaire,
  }) async {
    try {
      final actor = FirebaseService.currentMatricule ?? 'inconnu';
      await _db.collection('postes_vacants').doc(posteId).update({
        'statut_validation': approuve ? 'valide' : 'rejete',
        if (commentaire != null && commentaire.trim().isNotEmpty)
          'commentaire_validation': commentaire.trim(),
      });

      await AuditService.append(
        event: '${approuve ? 'validation' : 'rejet'}_poste:$posteId',
        actorRef: actor,
      );
      return const Ok(null);
    } catch (e) {
      return Err('Action impossible : ${e.toString()}');
    }
  }

  String _iso(dynamic ts) {
    if (ts is Timestamp) return ts.toDate().toIso8601String();
    if (ts is String) return ts;
    return DateTime.now().toIso8601String();
  }
}
