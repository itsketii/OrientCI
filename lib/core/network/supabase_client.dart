import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Session locale — remplace Supabase. L'identité et le rôle sont
/// stockés dans le Keystore Android / Keychain iOS via flutter_secure_storage
/// et mis en cache en mémoire pour un accès synchrone dans le routeur.
class SupabaseService {
  static const _storage = FlutterSecureStorage();
  static const _kUserId = 'orient_uid';
  static const _kRole = 'orient_role';

  static String? _userId;
  static String? _role;

  static String? get currentUserId => _userId;
  static String? get currentRole => _role;
  static bool get isLoggedIn => _userId != null;

  /// À appeler au démarrage (avant runApp) pour restaurer la session.
  static Future<void> init() async {
    _userId = await _storage.read(key: _kUserId);
    _role = await _storage.read(key: _kRole);
  }

  static Future<void> saveSession({
    required String userId,
    required String role,
  }) async {
    _userId = userId;
    _role = role;
    await Future.wait([
      _storage.write(key: _kUserId, value: userId),
      _storage.write(key: _kRole, value: role),
    ]);
  }

  static Future<void> signOut() async {
    _userId = null;
    _role = null;
    await Future.wait([
      _storage.delete(key: _kUserId),
      _storage.delete(key: _kRole),
    ]);
  }
}
