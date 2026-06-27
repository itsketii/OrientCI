import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/auth_repository.dart';

enum RegisterStep { identite, profil, securite }

/// Inscription en 3 étapes — réservée au rôle enseignant (voir
/// AuthRepository.register pour la justification de sécurité). Chaque
/// étape valide ses propres champs avant de passer à la suivante, pour
/// que l'utilisateur ne découvre pas dix erreurs d'un coup à la fin.
class RegisterViewModel extends ChangeNotifier {
  final AuthRepository _repo;
  RegisterViewModel(this._repo);

  RegisterStep _step = RegisterStep.identite;
  RegisterStep get step => _step;

  String matricule = '';
  String nom = '';
  String prenom = '';
  String etablissement = '';
  String specialite = '';
  String zoneSouhaitee = '';
  String anciennete = '';
  String pin = '';
  String confirmPin = '';

  String? matriculeError;
  String? nomError;
  String? prenomError;
  String? etablissementError;
  String? specialiteError;
  String? zoneError;
  String? ancienneteError;
  String? pinError;
  String? confirmPinError;
  String? globalError;

  bool loading = false;
  bool success = false;

  void update({
    String? matricule,
    String? nom,
    String? prenom,
    String? etablissement,
    String? specialite,
    String? zoneSouhaitee,
    String? anciennete,
    String? pin,
    String? confirmPin,
  }) {
    if (matricule != null) this.matricule = matricule;
    if (nom != null) this.nom = nom;
    if (prenom != null) this.prenom = prenom;
    if (etablissement != null) this.etablissement = etablissement;
    if (specialite != null) this.specialite = specialite;
    if (zoneSouhaitee != null) this.zoneSouhaitee = zoneSouhaitee;
    if (anciennete != null) this.anciennete = anciennete;
    if (pin != null) this.pin = pin;
    if (confirmPin != null) this.confirmPin = confirmPin;
    globalError = null;
    notifyListeners();
  }

  bool _validateIdentite() {
    matriculeError = Validators.matricule(matricule);
    nomError = Validators.nom(nom, champ: 'Nom');
    prenomError = Validators.nom(prenom, champ: 'Prénom');
    notifyListeners();
    return matriculeError == null && nomError == null && prenomError == null;
  }

  bool _validateProfil() {
    etablissementError = Validators.requiredField(etablissement, 'Établissement');
    specialiteError = Validators.requiredField(specialite, 'Spécialité');
    zoneError = Validators.requiredField(zoneSouhaitee, 'Zone souhaitée');
    ancienneteError = Validators.anciennete(anciennete);
    notifyListeners();
    return etablissementError == null &&
        specialiteError == null &&
        zoneError == null &&
        ancienneteError == null;
  }

  bool nextStep() {
    if (_step == RegisterStep.identite) {
      if (!_validateIdentite()) return false;
      _step = RegisterStep.profil;
      notifyListeners();
      return true;
    }
    if (_step == RegisterStep.profil) {
      if (!_validateProfil()) return false;
      _step = RegisterStep.securite;
      notifyListeners();
      return true;
    }
    return false;
  }

  void previousStep() {
    if (_step == RegisterStep.profil) {
      _step = RegisterStep.identite;
    } else if (_step == RegisterStep.securite) {
      _step = RegisterStep.profil;
    }
    globalError = null;
    notifyListeners();
  }

  Future<bool> submit() async {
    pinError = Validators.pin(pin);
    confirmPinError = Validators.confirmPin(pin, confirmPin);
    notifyListeners();
    if (pinError != null || confirmPinError != null) return false;

    loading = true;
    globalError = null;
    notifyListeners();

    final result = await _repo.register(
      matricule: matricule,
      pin: pin,
      nom: nom,
      prenom: prenom,
      etablissement: etablissement,
      specialite: specialite,
      zoneSouhaitee: zoneSouhaitee,
      ancienneteAnnees: int.tryParse(anciennete.trim()) ?? 0,
    );

    loading = false;
    result.fold(
      ok: (_) => success = true,
      err: (e) => globalError = e,
    );
    notifyListeners();
    return result.isOk;
  }
}
