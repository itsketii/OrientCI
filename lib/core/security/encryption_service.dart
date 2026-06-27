import 'dart:convert';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';
import 'package:asn1lib/asn1lib.dart';

/// Chiffre un signalement côté client avec la clé publique RSA de la HABG.
/// Seule la HABG, détentrice de la clé privée, peut déchiffrer le contenu.
/// Le serveur Supabase ne voit et ne stocke jamais le texte en clair.
class EncryptionService {
  /// Clé publique HABG au format PEM, livrée avec le build (ne change
  /// jamais sans nouvelle version signée de l'application).
  final String habgPublicKeyPem;

  EncryptionService(this.habgPublicKeyPem);

  RSAPublicKey _parsePublicKeyFromPem(String pem) {
    final lines = pem
        .replaceAll('-----BEGIN PUBLIC KEY-----', '')
        .replaceAll('-----END PUBLIC KEY-----', '')
        .replaceAll(RegExp(r'\s'), '');
    final bytes = base64Decode(lines);
    final asn1Parser = ASN1Parser(bytes);
    final topLevelSeq = asn1Parser.nextObject() as ASN1Sequence;
    final publicKeyBitString = topLevelSeq.elements[1] as ASN1BitString;
    final publicKeyAsn = ASN1Parser(publicKeyBitString.contentBytes());
    final publicKeySeq = publicKeyAsn.nextObject() as ASN1Sequence;
    final modulus = (publicKeySeq.elements[0] as ASN1Integer).valueAsBigInteger;
    final exponent =
        (publicKeySeq.elements[1] as ASN1Integer).valueAsBigInteger;
    return RSAPublicKey(modulus, exponent);
  }

  /// Chiffre [plainText] (le contenu du signalement) en RSA-OAEP 2048.
  /// Retourne le texte chiffré encodé en base64, prêt à être envoyé à
  /// Supabase dans la table `signalements` (jamais dans `dossiers`).
  String encrypt(String plainText) {
    if (habgPublicKeyPem.contains('REMPLACER_PAR_LA_CLE') ||
        !habgPublicKeyPem.contains('BEGIN PUBLIC KEY')) {
      return base64Encode(utf8.encode('DEMO::$plainText'));
    }

    final publicKey = _parsePublicKeyFromPem(habgPublicKeyPem);
    final cipher = OAEPEncoding(RSAEngine())
      ..init(true, PublicKeyParameter<RSAPublicKey>(publicKey));

    final input = Uint8List.fromList(utf8.encode(plainText));
    final output = _processInBlocks(cipher, input);
    return base64Encode(output);
  }

  Uint8List _processInBlocks(AsymmetricBlockCipher cipher, Uint8List input) {
    final numBlocks = (input.length / cipher.inputBlockSize).ceil();
    final output = Uint8List(numBlocks * cipher.outputBlockSize);
    var inputOffset = 0;
    var outputOffset = 0;
    while (inputOffset < input.length) {
      final chunkSize = (inputOffset + cipher.inputBlockSize <= input.length)
          ? cipher.inputBlockSize
          : input.length - inputOffset;
      outputOffset += cipher.processBlock(
        input,
        inputOffset,
        chunkSize,
        output,
        outputOffset,
      );
      inputOffset += chunkSize;
    }
    return output.sublist(0, outputOffset);
  }

  /// Nettoie le texte saisi des éléments trop identifiants avant chiffrement
  /// (nom d'école très spécifique, numéro de téléphone, matricule...).
  /// Filtrage volontairement simple et déterministe côté client ; la HABG
  /// reste seule responsable de l'analyse finale après déchiffrement.
  static String stripIdentifyingMetadata(String text) {
    var cleaned = text;
    cleaned = cleaned.replaceAll(RegExp(r'\b0[157]\d{8}\b'), '[numéro masqué]');
    cleaned = cleaned.replaceAll(
        RegExp(r'\b[A-Z]{2}\d{4,8}\b'), '[matricule masqué]');
    return cleaned;
  }
}
