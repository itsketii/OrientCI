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

  Future<Result<void, String>> register({
    required String matricule,
    required String pin,
    required String role,
    required String nom,
    required String prenom,
    String? etablissement,
    String? circonscription,
    String? specialite,
    String? zoneSouhaitee,
    int ancienneteAnnees = 0,
  }) async {
    final matriculeError = Validators.matricule(matricule);
    if (matriculeError != null) return Err(matriculeError);

    final pinError = Validators.pin(pin);
    if (pinError != null) return Err(pinError);

    if (nom.trim().length < 2 || prenom.trim().length < 2) {
      return const Err('Nom et prénom requis.');
    }

    const allowedRoles = {
      'enseignant',
      'directeur_ecole',
      'iepp_drena',
      'auditeur_habg',
    };
    if (!allowedRoles.contains(role)) return const Err('Rôle invalide.');

    try {
      final db = await DatabaseHelper.instance();
      final normalizedMatricule = matricule.trim().toUpperCase();
      final existing = await db.query(
        'users',
        where: 'matricule = ?',
        whereArgs: [normalizedMatricule],
        limit: 1,
      );
      if (existing.isNotEmpty) return const Err('Ce matricule existe déjà.');

      final now = DateTime.now().toIso8601String();
      final userId = DatabaseHelper.generateId();
      final pinHash =
          sha256.convert(utf8.encode('$normalizedMatricule:$pin')).toString();

      await db.transaction((txn) async {
        await txn.insert('users', {
          'id': userId,
          'matricule': normalizedMatricule,
          'pin_hash': pinHash,
          'role': role,
          'nom': nom.trim(),
          'prenom': prenom.trim(),
          'etablissement': _blankToNull(etablissement),
          'circonscription': _blankToNull(circonscription),
          'created_at': now,
        });

        if (role == 'enseignant') {
          final dossierId = DatabaseHelper.generateId();
          final reference =
              'REF-${DateTime.now().year}-${normalizedMatricule.replaceAll('-', '')}';
          await txn.insert('dossiers', {
            'id': dossierId,
            'enseignant_id': userId,
            'statut': 'en_attente',
            'reference': reference,
            'specialite': _blankToNull(specialite),
            'zone_souhaitee': _blankToNull(zoneSouhaitee),
            'anciennete_annees': ancienneteAnnees,
            'created_at': now,
          });
          await txn.insert('dossier_historique', {
            'id': DatabaseHelper.generateId(),
            'dossier_id': dossierId,
            'label': 'Compte créé et dossier soumis',
            'date': now,
          });
        }
      });

      await SupabaseService.saveSession(userId: userId, role: role);
      await DatabaseHelper.appendAudit(
        event: 'inscription:$role',
        actorRef: normalizedMatricule,
      );
      return const Ok(null);
    } catch (_) {
      return const Err('Inscription impossible pour le moment.');
    }
  }

  Future<void> signOut() async {
    final matricule = SupabaseService.currentUserId ?? 'inconnu';
    await DatabaseHelper.appendAudit(event: 'deconnexion', actorRef: matricule);
    await SupabaseService.signOut();
  }

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
