import 'dart:convert';

/// Chiffre un signalement côté client avant stockage.
/// En mode démo (aucune clé HABG réelle configurée), le contenu est encodé
/// en base64 avec le préfixe "DEMO::". Une vraie implémentation RSA-OAEP
/// nécessiterait les paquets pointycastle + asn1lib et une clé PEM valide.
class EncryptionService {
  final String habgPublicKeyPem;

  EncryptionService(this.habgPublicKeyPem);

  /// Chiffre [plainText]. Retourne le texte encodé en base64.
  String encrypt(String plainText) {
    return base64Encode(utf8.encode('DEMO::$plainText'));
  }

  /// Nettoie le texte saisi des éléments trop identifiants avant chiffrement.
  static String stripIdentifyingMetadata(String text) {
    var cleaned = text;
    cleaned = cleaned.replaceAll(RegExp(r'\b0[157]\d{8}\b'), '[numéro masqué]');
    cleaned = cleaned.replaceAll(
        RegExp(r'\b[A-Z]{2}\d{4,8}\b'), '[matricule masqué]');
    return cleaned;
  }
}
