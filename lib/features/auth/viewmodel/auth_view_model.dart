import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/auth_repository.dart';

enum AuthStep { matricule, pin }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo;

  AuthViewModel(this._repo);

  AuthStep _step = AuthStep.matricule;
  String _matricule = '';
  String? _matriculeError;
  String? _pinError;
  bool _loading = false;
  String? _globalError;

  AuthStep get step => _step;
  String? get matriculeError => _matriculeError;
  String? get pinError => _pinError;
  bool get loading => _loading;
  String? get globalError => _globalError;

  void setMatricule(String value) {
    _matricule = value;
    _matriculeError = null;
    _globalError = null;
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

  void backToMatricule() {
    _step = AuthStep.matricule;
    _pinError = null;
    _globalError = null;
    notifyListeners();
  }

  Future<void> signOut() => _repo.signOut();
}
