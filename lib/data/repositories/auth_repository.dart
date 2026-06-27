import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../core/network/supabase_client.dart';
import '../../core/utils/result.dart';
import '../../core/utils/validators.dart';
import '../local/database_helper.dart';

class AuthRepository {
  static const _maxAttempts = 5;
  static const _cooldownMinutes = 5;

  final _attemptLog = <DateTime>[];

  bool get _isRateLimited {
    final now = DateTime.now();
    _attemptLog.removeWhere(
      (t) => now.difference(t).inMinutes >= _cooldownMinutes,
    );
    return _attemptLog.length >= _maxAttempts;
  }

  /// Étape 1 — vérifie que le matricule existe dans la base locale.
  Future<Result<void, String>> checkMatricule(String matricule) async {
    final err = Validators.matricule(matricule);
    if (err != null) return Err(err);
    try {
      final db = await DatabaseHelper.instance();
      final rows = await db.query(
        'users',
        where: 'matricule = ?',
        whereArgs: [matricule.trim().toUpperCase()],
        limit: 1,
      );
      if (rows.isEmpty) return const Err('Matricule inconnu.');
      return const Ok(null);
    } catch (_) {
      return const Err('Erreur de base de données.');
    }
  }

  /// Étape 2 — vérifie le PIN (SHA-256 avec matricule comme sel) et ouvre
  /// la session locale.
  Future<Result<void, String>> login(String matricule, String pin) async {
    if (_isRateLimited) {
      return const Err('Trop de tentatives. Attendez 5 minutes.');
    }
    _attemptLog.add(DateTime.now());

    try {
      final m = matricule.trim().toUpperCase();
      final pinHash = sha256.convert(utf8.encode('$m:$pin')).toString();

      final db = await DatabaseHelper.instance();
      final rows = await db.query(
        'users',
        where: 'matricule = ? AND pin_hash = ?',
        whereArgs: [m, pinHash],
        limit: 1,
      );

      if (rows.isEmpty) return const Err('PIN incorrect.');

      final user = rows.first;
      await SupabaseService.saveSession(
        userId: user['id'] as String,
        role: user['role'] as String,
      );

      await DatabaseHelper.appendAudit(
        event: 'connexion',
        actorRef: m,
      );

      _attemptLog.clear();
      return const Ok(null);
    } catch (_) {
      return const Err('Erreur lors de la connexion.');
    }
  }

  Future<void> signOut() async {
    final matricule = SupabaseService.currentUserId ?? 'inconnu';
    await DatabaseHelper.appendAudit(event: 'deconnexion', actorRef: matricule);
    await SupabaseService.signOut();
  }
}
