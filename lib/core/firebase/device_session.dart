import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Après la première inscription ou connexion sur ce téléphone, le
/// matricule est mémorisé localement (Keystore/Keychain). La connexion
/// suivante ne demande alors plus que le code PIN — comme un
/// déverrouillage d'application bancaire. Si l'utilisateur change
/// d'appareil ou choisit "Changer de compte", la liaison est effacée et
/// le matricule est redemandé une fois.
class DeviceSession {
  static const _storage = FlutterSecureStorage();
  static const _key = 'orientci_device_matricule';

  static Future<String?> readMatricule() => _storage.read(key: _key);

  static Future<void> bind(String matricule) =>
      _storage.write(key: _key, value: matricule);

  static Future<void> forget() => _storage.delete(key: _key);
}
