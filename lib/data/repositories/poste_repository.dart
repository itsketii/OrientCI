import '../../core/network/supabase_client.dart';
import '../../core/utils/result.dart';
import '../../data/local/database_helper.dart';
import '../../domain/models/poste_vacant.dart';

class PosteRepository {
  Future<Result<List<PosteVacant>, String>> fetchPostes() async {
    try {
      final db = await DatabaseHelper.instance();
      final rows = await db.query(
        'postes_vacants',
        orderBy: 'created_at DESC',
      );
      final postes = rows.map((r) => PosteVacant.fromJson(r)).toList();
      return Ok(postes);
    } catch (e) {
      return Err('Impossible de charger les postes : ${e.toString()}');
    }
  }

  Future<Result<void, String>> declarerPoste(PosteVacant poste) async {
    try {
      final db = await DatabaseHelper.instance();
      final id = DatabaseHelper.generateId();
      await db.insert('postes_vacants', {
        'id': id,
        'matiere': poste.matiere,
        'region': poste.region,
        'niveau': poste.niveau,
        'urgence': poste.urgence,
        'declare_par': SupabaseService.currentUserId,
        'statut_validation': 'en_attente',
        'created_at': DateTime.now().toIso8601String(),
      });

      await DatabaseHelper.appendAudit(
        event: 'declaration_poste:${poste.matiere}/${poste.region}',
        actorRef: SupabaseService.currentUserId ?? 'inconnu',
      );

      return const Ok(null);
    } catch (e) {
      return Err('Déclaration échouée : ${e.toString()}');
    }
  }
}
