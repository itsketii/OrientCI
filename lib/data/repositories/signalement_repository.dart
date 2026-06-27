import 'dart:math';
import '../../core/security/encryption_service.dart';
import '../../core/utils/result.dart';
import '../../data/local/database_helper.dart';

class SignalementRepository {
  final String habgPublicKeyPem;

  SignalementRepository({required this.habgPublicKeyPem});

  Future<Result<String, String>> submitSignalement({
    required String categorie,
    required String description,
  }) async {
    try {
      final cleaned = EncryptionService.stripIdentifyingMetadata(description);
      final payload = '$categorie::$cleaned';
      final encrypted = EncryptionService(habgPublicKeyPem).encrypt(payload);
      final code = _generateTrackingCode();

      final db = await DatabaseHelper.instance();
      await db.insert('signalements', {
        'id': DatabaseHelper.generateId(),
        'tracking_code': code,
        'contenu_chiffre': encrypted,
        'categorie': categorie,
        'statut': 'recu',
        'created_at': DateTime.now().toIso8601String(),
      });

      await DatabaseHelper.appendAudit(
        event: 'signalement:$categorie',
        actorRef: 'anonyme',
      );

      return Ok(code);
    } catch (e) {
      return Err('Envoi échoué : ${e.toString()}');
    }
  }

  String _generateTrackingCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    final p1 = List.generate(3, (_) => chars[rand.nextInt(chars.length)]).join();
    final p2 = List.generate(4, (_) => chars[rand.nextInt(chars.length)]).join();
    return '$p1-$p2';
  }
}
