import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/auth_repository.dart';

/// Deux modes d'écran selon que cet appareil est déjà lié à un matricule :
/// - [pinOnly] : appareil reconnu, on ne redemande que le code PIN.
/// - [matriculeEtPin] : premier accès sur cet appareil, ou après
///   "Changer de compte" — on redemande le matricule une fois.
enum LoginMode { loading, pinOnly, matriculeEtPin }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo;
  AuthViewModel(this._repo);

  LoginMode _mode = LoginMode.loading;
  String? _boundMatricule;
  String _matricule = '';

  String? _matriculeError;
  String? _pinError;
  bool _loading = false;
  String? _globalError;

  LoginMode get mode => _mode;
  String? get boundMatricule => _boundMatricule;
  String? get matriculeError => _matriculeError;
  String? get pinError => _pinError;
  bool get loading => _loading;
  String? get globalError => _globalError;

  /// À appeler à l'ouverture de l'écran : détermine si on affiche le
  /// formulaire complet ou seulement le champ PIN.
  Future<void> init() async {
    final bound = await _repo.deviceMatricule();
    _boundMatricule = bound;
    _mode = bound != null ? LoginMode.pinOnly : LoginMode.matriculeEtPin;
    notifyListeners();
  }

  void setMatricule(String value) {
    _matricule = value;
    _matriculeError = null;
    _globalError = null;
    notifyListeners();
  }

  Future<bool> login(String pin) async {
    _pinError = Validators.pin(pin);
    if (_mode == LoginMode.matriculeEtPin) {
      _matriculeError = Validators.matricule(_matricule);
    }
    if (_pinError != null || _matriculeError != null) {
      notifyListeners();
      return false;
    }

    _loading = true;
    _globalError = null;
    notifyListeners();

    final matricule = _mode == LoginMode.pinOnly ? _boundMatricule! : _matricule;
    final result = await _repo.login(matricule, pin);

    _loading = false;
    if (result.isErr) _globalError = result.error;
    notifyListeners();
    return result.isOk;
  }

  /// "Ce n'est pas vous ?" — efface la liaison d'appareil et repasse en
  /// mode formulaire complet.
  Future<void> forgetDevice() async {
    await _repo.forgetDevice();
    _boundMatricule = null;
    _matricule = '';
    _mode = LoginMode.matriculeEtPin;
    _globalError = null;
    notifyListeners();
  }
}
