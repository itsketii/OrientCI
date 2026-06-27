import 'dart:async';
import '../../core/utils/result.dart';
import '../../data/local/database_helper.dart';
import '../../domain/models/dossier.dart';

class DossierRepository {
  Future<Result<Dossier?, String>> fetchDossier(String userId) async {
    try {
      final db = await DatabaseHelper.instance();
      final rows = await db.query(
        'dossiers',
        where: 'enseignant_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
        limit: 1,
      );
      if (rows.isEmpty) return const Ok(null);

      final row = rows.first;
      final histRows = await db.query(
        'dossier_historique',
        where: 'dossier_id = ?',
        whereArgs: [row['id']],
        orderBy: 'date ASC',
      );

      final dossier = Dossier.fromJson({
        ...row,
        'historique': histRows,
      });
      return Ok(dossier);
    } catch (e) {
      return Err('Impossible de charger le dossier : ${e.toString()}');
    }
  }

  /// Émet une fois avec les données actuelles. Pour une vraie mise à jour
  /// temps réel, appeler loadDossier() depuis le ViewModel.
  Stream<Dossier?> watchDossier(String userId) {
    return Stream.fromFuture(
      fetchDossier(userId).then((r) => r.isOk ? r.value : null),
    );
  }
}
