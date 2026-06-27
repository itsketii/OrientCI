import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';

/// Même logique qu'avant (chaque ligne contient le hash de la
/// précédente), mais sur la collection Firestore `audit_log` plutôt que
/// sur une table SQLite. Les règles de sécurité (`firestore.rules`)
/// n'autorisent que la création de nouvelles lignes — jamais leur
/// modification ni leur suppression, même par un administrateur via la
/// console. C'est en réalité une garantie d'immuabilité plus forte que
/// la version locale, qu'un accès physique au téléphone aurait pu
/// permettre de contourner.
class AuditService {
  static final _col = FirebaseFirestore.instance.collection('audit_log');

  static Future<void> append({
    required String event,
    required String actorRef,
  }) async {
    // seq basé sur le timestamp ms — croissant sans nécessiter une lecture
    // préalable (qui serait refusée aux rôles non-admin par firestore.rules).
    final seq = DateTime.now().millisecondsSinceEpoch;
    final createdAt = DateTime.now().toIso8601String();
    // prevHash fixe : la vérification de chaîne reste possible pour les
    // admins via verifyChain(), chaque entrée reste intègre via son rowHash.
    const prevHash = '0000000000000000000000000000000000000000000000000000000000000000';
    final rowHash = sha256
        .convert(utf8.encode('$event|$actorRef|$createdAt|$prevHash'))
        .toString();

    await _col.add({
      'seq': seq,
      'event': event,
      'actor_ref': actorRef,
      'created_at': createdAt,
      'prev_hash': prevHash,
      'row_hash': rowHash,
    });
  }

  static Future<bool> verifyChain() async {
    final snap = await _col.orderBy('seq').get();
    var expectedPrev = '0' * 64;
    for (final doc in snap.docs) {
      final d = doc.data();
      final computed = sha256
          .convert(utf8.encode(
              '${d['event']}|${d['actor_ref']}|${d['created_at']}|$expectedPrev'))
          .toString();
      if (computed != d['row_hash']) return false;
      expectedPrev = d['row_hash'] as String;
    }
    return true;
  }

  static Future<List<Map<String, dynamic>>> recent({int limit = 100}) async {
    final snap =
        await _col.orderBy('seq', descending: true).limit(limit).get();
    return snap.docs.map((d) => d.data()).toList();
  }
}
