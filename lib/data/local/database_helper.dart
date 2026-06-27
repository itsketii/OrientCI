import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import '../../core/security/key_manager.dart';
import 'web_storage_stub.dart' if (dart.library.html) 'web_storage_web.dart';

/// Base de données locale chiffrée (SQLCipher) — source unique de vérité.
/// Aucun backend distant n'est requis : toutes les lectures et écritures
/// passent par cette couche.
class DatabaseHelper {
  static dynamic _db;

  static Future<dynamic> instance() async {
    if (_db != null) return _db!;
    if (kIsWeb) {
      _db = _WebDatabase.open();
      await _ensureDemoData(_db);
      return _db!;
    }

    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'orientci_secure.db');
    final key = await KeyManager.getOrCreateDbKey();

    _db = await openDatabase(
      path,
      password: key,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) => _ensureDemoData(db),
      onOpen: _ensureDemoData,
    );
    return _db!;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        matricule TEXT NOT NULL UNIQUE,
        pin_hash TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN
          ('enseignant','directeur_ecole','iepp_drena','auditeur_habg','administrateur')),
        nom TEXT,
        prenom TEXT,
        etablissement TEXT,
        circonscription TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE dossiers (
        id TEXT PRIMARY KEY,
        enseignant_id TEXT NOT NULL REFERENCES users(id),
        statut TEXT NOT NULL CHECK(statut IN
          ('en_attente','validee','effective','refusee')),
        reference TEXT NOT NULL UNIQUE,
        specialite TEXT,
        zone_souhaitee TEXT,
        anciennete_annees INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE dossier_historique (
        id TEXT PRIMARY KEY,
        dossier_id TEXT NOT NULL REFERENCES dossiers(id),
        label TEXT NOT NULL,
        date TEXT NOT NULL,
        hash TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE postes_vacants (
        id TEXT PRIMARY KEY,
        matiere TEXT NOT NULL,
        region TEXT NOT NULL,
        niveau TEXT,
        urgence TEXT CHECK(urgence IN ('critique','urgent','moyen','faible')),
        declare_par TEXT,
        statut_validation TEXT DEFAULT 'en_attente',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE signalements (
        id TEXT PRIMARY KEY,
        tracking_code TEXT NOT NULL UNIQUE,
        contenu_chiffre TEXT NOT NULL,
        categorie TEXT NOT NULL,
        statut TEXT DEFAULT 'recu',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE audit_log (
        seq INTEGER PRIMARY KEY AUTOINCREMENT,
        event TEXT NOT NULL,
        actor_ref TEXT NOT NULL,
        created_at TEXT NOT NULL,
        prev_hash TEXT NOT NULL,
        row_hash TEXT NOT NULL
      )
    ''');

    await _ensureDemoData(db);
  }

  static Future<void> _ensureDemoData(dynamic db) async {
    final usersTable = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: 'type = ? AND name = ?',
      whereArgs: ['table', 'users'],
      limit: 1,
    );
    if (usersTable.isEmpty) return;
    await _seedDemoData(db);
  }

  // Données de démonstration — PIN "123456" pour tous les comptes
  static Future<void> _seedDemoData(dynamic db) async {
    final now = DateTime.now().toIso8601String();

    final demoUsers = [
      {
        'id': 'u-ens-001',
        'matricule': 'ENS001',
        'role': 'enseignant',
        'nom': 'Koné',
        'prenom': 'Fatim',
        'etablissement': 'Lycée Technique Abidjan',
        'circonscription': 'Abidjan 1',
      },
      {
        'id': 'u-dir-001',
        'matricule': 'DIR001',
        'role': 'directeur_ecole',
        'nom': 'Touré',
        'prenom': 'Amadou',
        'etablissement': 'CEG de Bouaké',
        'circonscription': 'Bouaké',
      },
      {
        'id': 'u-adm-001',
        'matricule': 'ADM001',
        'role': 'administrateur',
        'nom': 'Admin',
        'prenom': 'OrientCI',
        'etablissement': null,
        'circonscription': null,
      },
      {
        'id': 'u-aud-001',
        'matricule': 'AUD001',
        'role': 'auditeur_habg',
        'nom': 'Yao',
        'prenom': 'Kouassi',
        'etablissement': null,
        'circonscription': null,
      },
      {
        'id': 'u-iep-001',
        'matricule': 'IEP001',
        'role': 'iepp_drena',
        'nom': 'Diallo',
        'prenom': 'Moussa',
        'etablissement': null,
        'circonscription': 'Abidjan 1',
      },
    ];

    for (final u in demoUsers) {
      final hash =
          sha256.convert(utf8.encode('${u['matricule']}:123456')).toString();
      await db.insert(
        'users',
        {
          'id': u['id'],
          'matricule': u['matricule'],
          'pin_hash': hash,
          'role': u['role'],
          'nom': u['nom'],
          'prenom': u['prenom'],
          'etablissement': u['etablissement'],
          'circonscription': u['circonscription'],
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await db.insert(
      'dossiers',
      {
        'id': 'd-001',
        'enseignant_id': 'u-ens-001',
        'statut': 'en_attente',
        'reference': 'REF-2024-001',
        'specialite': 'Mathématiques',
        'zone_souhaitee': 'Abidjan',
        'anciennete_annees': 5,
        'created_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await db.insert(
      'dossier_historique',
      {
        'id': 'dh-001',
        'dossier_id': 'd-001',
        'label': 'Dossier soumis',
        'date': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    final postes = [
      {
        'id': 'p-001',
        'matiere': 'Mathématiques',
        'region': 'Abidjan',
        'niveau': 'Lycée',
        'urgence': 'urgent'
      },
      {
        'id': 'p-002',
        'matiere': 'Français',
        'region': 'Bouaké',
        'niveau': 'Collège',
        'urgence': 'critique'
      },
      {
        'id': 'p-003',
        'matiere': 'SVT',
        'region': 'San-Pédro',
        'niveau': 'Lycée',
        'urgence': 'moyen'
      },
    ];
    for (final p in postes) {
      await db.insert(
        'postes_vacants',
        {
          'id': p['id'],
          'matiere': p['matiere'],
          'region': p['region'],
          'niveau': p['niveau'],
          'urgence': p['urgence'],
          'statut_validation': 'en_attente',
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  /// Ajoute une entrée immuable au journal d'audit local. Chaque ligne
  /// contient le hash de la précédente : la chaîne ne peut pas être réécrite
  /// sans que l'incohérence soit détectée.
  static Future<void> appendAudit({
    required String event,
    required String actorRef,
  }) async {
    final db = await instance();
    final last = await db.query('audit_log', orderBy: 'seq DESC', limit: 1);
    final prevHash = last.isEmpty ? '0' * 64 : last.first['row_hash'] as String;
    final createdAt = DateTime.now().toIso8601String();
    final rowHash = sha256
        .convert(utf8.encode('$event|$actorRef|$createdAt|$prevHash'))
        .toString();

    await db.insert('audit_log', {
      'event': event,
      'actor_ref': actorRef,
      'created_at': createdAt,
      'prev_hash': prevHash,
      'row_hash': rowHash,
    });
  }

  static Future<bool> verifyAuditChain() async {
    final db = await instance();
    final rows = await db.query('audit_log', orderBy: 'seq ASC');
    var expectedPrev = '0' * 64;
    for (final row in rows) {
      final computed = sha256
          .convert(utf8.encode(
              '${row['event']}|${row['actor_ref']}|${row['created_at']}|$expectedPrev'))
          .toString();
      if (computed != row['row_hash']) return false;
      expectedPrev = row['row_hash'] as String;
    }
    return true;
  }

  /// Génère un identifiant UUID v4 via CSPRNG.
  static String generateId() {
    final rand = Random.secure();
    final bytes = List.generate(16, (_) => rand.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

class _WebDatabase {
  static const _storageKey = 'orientci_web_database_v2';

  final Map<String, List<Map<String, dynamic>>> _tables;

  _WebDatabase(this._tables);

  static _WebDatabase open() {
    final raw = readWebStorage(_storageKey);
    if (raw == null || raw.isEmpty) return _WebDatabase(_emptyTables());

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return _WebDatabase({
        for (final entry in _emptyTables().entries)
          entry.key: (decoded[entry.key] as List<dynamic>? ?? [])
              .map((row) => Map<String, dynamic>.from(row as Map))
              .toList(),
      });
    } catch (_) {
      return _WebDatabase(_emptyTables());
    }
  }

  static Map<String, List<Map<String, dynamic>>> _emptyTables() => {
        'users': <Map<String, dynamic>>[],
        'dossiers': <Map<String, dynamic>>[],
        'dossier_historique': <Map<String, dynamic>>[],
        'postes_vacants': <Map<String, dynamic>>[],
        'signalements': <Map<String, dynamic>>[],
        'audit_log': <Map<String, dynamic>>[],
      };

  Future<List<Map<String, dynamic>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    if (table == 'sqlite_master') {
      final name = whereArgs != null && whereArgs.length > 1
          ? whereArgs[1]?.toString()
          : null;
      final exists = name != null && _tables.containsKey(name);
      return exists
          ? [
              {'name': name}
            ]
          : [];
    }

    var rows = List<Map<String, dynamic>>.from(_tables[table] ?? const []);
    rows = rows.where((row) => _matches(row, where, whereArgs)).toList();
    _sort(rows, orderBy);
    if (limit != null && rows.length > limit) rows = rows.take(limit).toList();

    if (columns != null) {
      rows = rows
          .map((row) => {
                for (final column in columns)
                  if (row.containsKey(column)) column: row[column],
              })
          .toList();
    }

    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<void> insert(
    String table,
    Map<String, Object?> values, {
    dynamic conflictAlgorithm,
  }) async {
    final rows = _tables.putIfAbsent(table, () => <Map<String, dynamic>>[]);
    final row = Map<String, dynamic>.from(values);

    if (table == 'audit_log') {
      row['seq'] ??= rows.length + 1;
    }

    final existingIndex = rows.indexWhere((existing) {
      if (row['id'] != null && existing['id'] == row['id']) return true;
      if (table == 'users' &&
          row['matricule'] != null &&
          existing['matricule'] == row['matricule']) {
        return true;
      }
      if (table == 'dossiers' &&
          row['reference'] != null &&
          existing['reference'] == row['reference']) {
        return true;
      }
      if (table == 'signalements' &&
          row['tracking_code'] != null &&
          existing['tracking_code'] == row['tracking_code']) {
        return true;
      }
      return false;
    });

    if (existingIndex >= 0) {
      if (conflictAlgorithm == ConflictAlgorithm.ignore) return;
      rows[existingIndex] = row;
    } else {
      rows.add(row);
    }
    _persist();
  }

  Future<T> transaction<T>(Future<T> Function(_WebDatabase txn) action) async {
    final result = await action(this);
    _persist();
    return result;
  }

  bool _matches(
    Map<String, dynamic> row,
    String? where,
    List<Object?>? args,
  ) {
    if (where == null || where.trim().isEmpty) return true;
    final normalized = where.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (normalized == 'matricule = ?') {
      return row['matricule'] == args?[0];
    }
    if (normalized == 'matricule = ? AND pin_hash = ?') {
      return row['matricule'] == args?[0] && row['pin_hash'] == args?[1];
    }
    if (normalized == 'enseignant_id = ?') {
      return row['enseignant_id'] == args?[0];
    }
    if (normalized == 'dossier_id = ?') {
      return row['dossier_id'] == args?[0];
    }

    return true;
  }

  void _sort(List<Map<String, dynamic>> rows, String? orderBy) {
    if (orderBy == null) return;
    final parts = orderBy.split(RegExp(r'\s+'));
    final column = parts.first;
    final descending =
        parts.length > 1 && parts[1].toUpperCase().contains('DESC');

    rows.sort((a, b) {
      final av = a[column];
      final bv = b[column];
      final compared = Comparable.compare(
        av is Comparable ? av : av.toString(),
        bv is Comparable ? bv : bv.toString(),
      );
      return descending ? -compared : compared;
    });
  }

  void _persist() {
    writeWebStorage(_storageKey, jsonEncode(_tables));
  }
}
