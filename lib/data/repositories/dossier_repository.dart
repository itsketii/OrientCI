import '../../core/utils/result.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/dossier.dart';

class DossierRepository {
  final _db = FirebaseFirestore.instance;

  Future<Result<Dossier?, String>> fetchDossier(String matricule) async {
    try {
      final dossierSnap = await _db
          .collection('dossiers')
          .where('enseignant_id', isEqualTo: matricule)
          .orderBy('created_at', descending: true)
          .limit(1)
          .get();

      if (dossierSnap.docs.isEmpty) return const Ok(null);
      final doc = dossierSnap.docs.first;

      final histSnap = await _db
          .collection('dossier_historique')
          .where('dossier_id', isEqualTo: doc.id)
          .orderBy('date')
          .get();

      final data = doc.data();
      final dossier = Dossier.fromJson({
        ...data,
        'id': doc.id,
        'created_at': _iso(data['created_at']),
        'historique': histSnap.docs.map((h) {
          final hd = h.data();
          return {...hd, 'date': _iso(hd['date'])};
        }).toList(),
      });
      return Ok(dossier);
    } catch (e) {
      return Err('Impossible de charger le dossier : ${e.toString()}');
    }
  }

  String _iso(dynamic ts) {
    if (ts is Timestamp) return ts.toDate().toIso8601String();
    if (ts is String) return ts;
    return DateTime.now().toIso8601String();
  }
}
