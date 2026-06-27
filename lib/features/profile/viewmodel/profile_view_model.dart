import 'package:flutter/foundation.dart';
import '../../../core/security/key_manager.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../domain/models/profile.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileRepository _repo;
  ProfileViewModel(this._repo);

  Profile? _profile;
  bool _loading = false;
  String? _error;
  bool _biometricEnabled = true;

  // Changement de PIN
  bool _changingPin = false;
  String? _pinError;
  String? _pinSuccess;

  Profile? get profile => _profile;
  bool get loading => _loading;
  String? get error => _error;
  bool get biometricEnabled => _biometricEnabled;
  bool get changingPin => _changingPin;
  String? get pinError => _pinError;
  String? get pinSuccess => _pinSuccess;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    _biometricEnabled = await KeyManager.isBiometricEnabled();
    final result = await _repo.fetchProfile();

    _loading = false;
    result.fold(ok: (p) => _profile = p, err: (e) => _error = e);
    notifyListeners();
  }

  Future<void> toggleBiometric(bool value) async {
    _biometricEnabled = value;
    notifyListeners();
    await KeyManager.setBiometricEnabled(value);
  }

  Future<bool> changePin(String currentPin, String newPin, String confirmPin) async {
    _pinError = Validators.pin(currentPin) != null ? 'PIN actuel invalide.' : null;
    _pinError ??= Validators.confirmPin(newPin, confirmPin);
    _pinSuccess = null;
    if (_pinError != null) {
      notifyListeners();
      return false;
    }

    _changingPin = true;
    notifyListeners();

    final result = await _repo.changePin(currentPin: currentPin, newPin: newPin);

    _changingPin = false;
    result.fold(
      ok: (_) => _pinSuccess = 'Code PIN modifié avec succès.',
      err: (e) => _pinError = e,
    );
    notifyListeners();
    return result.isOk;
  }

  void clearPinMessages() {
    _pinError = null;
    _pinSuccess = null;
    notifyListeners();
  }
}
