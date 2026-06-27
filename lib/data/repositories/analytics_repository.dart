import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/result.dart';
import '../../domain/models/analytics.dart';

/// Les requêtes d'agrégation (.count()) sont une fonctionnalité native
/// de Firestore, disponible directement depuis le client — gratuite et
/// sans Cloud Function, contrairement à ce que beaucoup pensent.
class AnalyticsRepository {
  final _db = FirebaseFirestore.instance;

  Future<Result<Analytics, String>> fetch() async {
    try {
      final enseignantsCount = await _db
          .collection('users')
          .where('role', isEqualTo: 'enseignant')
          .count()
          .get();
      final auditCount = await _db.collection('audit_log').count().get();

      final postesSnap = await _db.collection('postes_vacants').get();
      final postesByStatut = <String, int>{'en_attente': 0, 'valide': 0, 'rejete': 0};
      for (final d in postesSnap.docs) {
        final s = (d.data()['statut_validation'] as String?) ?? 'en_attente';
        postesByStatut[s] = (postesByStatut[s] ?? 0) + 1;
      }

      final dossiersSnap = await _db.collection('dossiers').get();
      final dossiersByStatut = <String, int>{
        'en_attente': 0, 'validee': 0, 'effective': 0, 'refusee': 0,
      };
      for (final d in dossiersSnap.docs) {
        final s = (d.data()['statut'] as String?) ?? 'en_attente';
        dossiersByStatut[s] = (dossiersByStatut[s] ?? 0) + 1;
      }

      final totalPostes = postesSnap.size == 0 ? 1 : postesSnap.size;
      final tauxValidation = (((postesByStatut['valide'] ?? 0) / totalPostes) * 100).round();

      return Ok(Analytics(
        nbEnseignants: enseignantsCount.count ?? 0,
        nbAuditLog: auditCount.count ?? 0,
        postesByStatut: postesByStatut,
        dossiersByStatut: dossiersByStatut,
        tauxValidation: tauxValidation,
      ));
    } catch (e) {
      return Err('Impossible de charger les statistiques : ${e.toString()}');
    }
  }
}
