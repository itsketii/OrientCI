import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class KeyManager {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _dbKeyAlias = 'orientci_sqlcipher_key';
  static const _sessionAlias = 'orientci_session_token';

  static Future<String> getOrCreateDbKey() async {
    final existing = await _storage.read(key: _dbKeyAlias);
    if (existing != null) return existing;
    final newKey = _generateSecureKey();
    await _storage.write(key: _dbKeyAlias, value: newKey);
    return newKey;
  }

  static Future<void> saveSession(String token) =>
      _storage.write(key: _sessionAlias, value: token);

  static Future<String?> readSession() => _storage.read(key: _sessionAlias);

  static Future<void> clearAll() => _storage.deleteAll();

  // 256 bits from Random.secure() — cryptographically strong CSPRNG.
  // Ancien code utilisait identityHashCode + DateTime (prévisible, non sûr).
  static String _generateSecureKey() {
    final rand = Random.secure();
    final bytes = Uint8List(32);
    for (var i = 0; i < 32; i++) {
      bytes[i] = rand.nextInt(256);
    }
    return base64Url.encode(bytes);
  }

  static Future<bool> requireBiometricUnlock() async {
    final enabled = await isBiometricEnabled();
    if (!enabled) return true;
    final auth = LocalAuthentication();
    final canCheck =
        await auth.canCheckBiometrics || await auth.isDeviceSupported();
    if (!canCheck) return true;
    return auth.authenticate(
      localizedReason: 'Confirmez votre identité pour continuer',
      options:
          const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
    );
  }

  static const _biometricPrefAlias = 'orientci_biometric_enabled';

  /// Activée par défaut (sécurité maximale) ; l'utilisateur peut la
  /// désactiver depuis l'écran Profil & sécurité.
  static Future<bool> isBiometricEnabled() async {
    final v = await _storage.read(key: _biometricPrefAlias);
    return v != 'false';
  }

  static Future<void> setBiometricEnabled(bool enabled) =>
      _storage.write(key: _biometricPrefAlias, value: enabled.toString());
}
