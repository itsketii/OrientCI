import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/result.dart';
import '../../domain/models/texte_officiel.dart';

class TextesRepository {
  final _db = FirebaseFirestore.instance;

  Future<Result<List<TexteOfficiel>, String>> fetchTextes() async {
    try {
      final snap = await _db.collection('textes_officiels').orderBy('created_at', descending: true).get();
      final textes = snap.docs.map((d) => TexteOfficiel.fromJson({...d.data(), 'id': d.id})).toList();
      return Ok(textes);
    } catch (e) {
      return Err('Impossible de charger les textes officiels : ${e.toString()}');
    }
  }
}
