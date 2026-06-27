import 'package:flutter/foundation.dart';
import '../../../core/security/key_manager.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/signalement_repository.dart';

class SignalementViewModel extends ChangeNotifier {
  final SignalementRepository _repo;

  SignalementViewModel(this._repo);

  String _categorie = categories.first;
  String? _trackingCode;
  bool _sending = false;
  String? _error;
  bool _biometricPassed = false;

  String get categorie => _categorie;
  String? get trackingCode => _trackingCode;
  bool get sending => _sending;
  String? get error => _error;
  bool get biometricPassed => _biometricPassed;
  bool get submitted => _trackingCode != null;

  static const categories = [
    'Mouton pédagogique',
    'Mutation abusive',
    'Vente de poste',
    'Affectation injuste',
    'Prime impayée',
    'Faux diplôme',
    'Autre',
  ];

  Future<bool> requestBiometric() async {
    final ok = await KeyManager.requireBiometricUnlock();
    _biometricPassed = ok;
    notifyListeners();
    return ok;
  }

  void setCategorie(String value) {
    _categorie = value;
    notifyListeners();
  }

  Future<void> submit(String description) async {
    if (description.trim().length < 20) {
      _error = 'Description trop courte (20 caractères minimum).';
      notifyListeners();
      return;
    }
    _sending = true;
    _error = null;
    notifyListeners();

    final result = await _repo.submitSignalement(
      categorie: _categorie,
      description: description,
    );

    _sending = false;
    result.fold(
      ok: (code) => _trackingCode = code,
      err: (e) => _error = e,
    );
    notifyListeners();
  }

  void reset() {
    _trackingCode = null;
    _categorie = categories.first;
    _error = null;
    notifyListeners();
  }
}
