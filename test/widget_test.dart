import 'package:flutter_test/flutter_test.dart';
import 'package:orientci/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('matricule valide', () {
      expect(Validators.matricule('ENS001'), isNull);
      expect(Validators.matricule('ADM001'), isNull);
    });

    test('matricule invalide', () {
      expect(Validators.matricule(''), isNotNull);
      expect(Validators.matricule('AB'), isNotNull); // trop court
    });

    test('pin valide', () {
      expect(Validators.pin('123456'), isNull);
      expect(Validators.pin('000000'), isNull);
    });

    test('pin invalide', () {
      expect(Validators.pin(''), isNotNull);
      expect(Validators.pin('1234'), isNotNull);  // trop court
      expect(Validators.pin('12345A'), isNotNull); // lettres
    });

    test('signalement texte valide', () {
      expect(Validators.signalementText('A' * 20), isNull);
    });

    test('signalement texte trop court', () {
      expect(Validators.signalementText('trop court'), isNotNull);
    });
  });
}
