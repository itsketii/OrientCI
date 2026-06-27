import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/auth_repository.dart';

enum AuthStep { matricule, pin }

enum AuthMode { login, register }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo;

  AuthViewModel(this._repo);

  AuthMode _mode = AuthMode.login;
  AuthStep _step = AuthStep.matricule;
  String _matricule = '';
  String _role = 'enseignant';
  String _nom = '';
  String _prenom = '';
  String _etablissement = '';
  String _circonscription = '';
  String _specialite = '';
  String _zoneSouhaitee = '';
  int _ancienneteAnnees = 0;
  String? _matriculeError;
  String? _pinError;
  String? _formError;
  bool _loading = false;
  String? _globalError;

  AuthMode get mode => _mode;
  AuthStep get step => _step;
  String get role => _role;
  int get ancienneteAnnees => _ancienneteAnnees;
  String? get matriculeError => _matriculeError;
  String? get pinError => _pinError;
  String? get formError => _formError;
  bool get loading => _loading;
  String? get globalError => _globalError;

  void setMode(AuthMode mode) {
    _mode = mode;
    _step = AuthStep.matricule;
    _matriculeError = null;
    _pinError = null;
    _formError = null;
    _globalError = null;
    notifyListeners();
  }

  void setMatricule(String value) {
    _matricule = value;
    _matriculeError = null;
    _globalError = null;
    notifyListeners();
  }

  void setRole(String value) {
    _role = value;
    _formError = null;
    notifyListeners();
  }

  void setNom(String value) {
    _nom = value;
    _formError = null;
  }

  void setPrenom(String value) {
    _prenom = value;
    _formError = null;
  }

  void setEtablissement(String value) => _etablissement = value;

  void setCirconscription(String value) => _circonscription = value;

  void setSpecialite(String value) => _specialite = value;

  void setZoneSouhaitee(String value) => _zoneSouhaitee = value;

  void setAncienneteAnnees(int value) {
    _ancienneteAnnees = value.clamp(0, 45);
    notifyListeners();
  }

  Future<bool> continueToPin() async {
    _matriculeError = Validators.matricule(_matricule);
    if (_matriculeError != null) {
      notifyListeners();
      return false;
    }
    _loading = true;
    _globalError = null;
    notifyListeners();

    final result = await _repo.checkMatricule(_matricule);
    _loading = false;
    result.fold(
      ok: (_) => _step = AuthStep.pin,
      err: (e) => _globalError = e,
    );
    notifyListeners();
    return result.isOk;
  }

  Future<bool> login(String pin) async {
    _pinError = Validators.pin(pin);
    if (_pinError != null) {
      notifyListeners();
      return false;
    }
    _loading = true;
    _globalError = null;
    notifyListeners();

    final result = await _repo.login(_matricule, pin);
    _loading = false;
    if (result.isErr) _globalError = result.error;
    notifyListeners();
    return result.isOk;
  }

  Future<bool> register(String pin) async {
    _matriculeError = Validators.matricule(_matricule);
    _pinError = Validators.pin(pin);
    _formError = null;
    if (_nom.trim().length < 2 || _prenom.trim().length < 2) {
      _formError = 'Nom et prénom requis.';
    }
    if (_matriculeError != null || _pinError != null || _formError != null) {
      notifyListeners();
      return false;
    }

    _loading = true;
    _globalError = null;
    notifyListeners();

    final result = await _repo.register(
      matricule: _matricule,
      pin: pin,
      role: _role,
      nom: _nom,
      prenom: _prenom,
      etablissement: _etablissement,
      circonscription: _circonscription,
      specialite: _specialite,
      zoneSouhaitee: _zoneSouhaitee,
      ancienneteAnnees: _ancienneteAnnees,
    );

    _loading = false;
    if (result.isErr) _globalError = result.error;
    notifyListeners();
    return result.isOk;
  }

  void backToMatricule() {
    _step = AuthStep.matricule;
    _pinError = null;
    _globalError = null;
    notifyListeners();
  }

  Future<void> signOut() => _repo.signOut();
}
