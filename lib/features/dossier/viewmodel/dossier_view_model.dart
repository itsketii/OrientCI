import 'package:flutter/foundation.dart';
import '../../../core/network/supabase_client.dart';
import '../../../core/security/key_manager.dart';
import '../../../core/utils/result.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/repositories/dossier_repository.dart';
import '../../../domain/models/dossier.dart';

class DossierViewModel extends ChangeNotifier {
  final DossierRepository _repo;

  DossierViewModel(this._repo);

  Dossier? _dossier;
  bool _loading = false;
  String? _error;
  bool? _chainIntact;
  bool _biometricPassed = false;

  Dossier? get dossier => _dossier;
  bool get loading => _loading;
  String? get error => _error;
  bool? get chainIntact => _chainIntact;
  bool get biometricPassed => _biometricPassed;

  Future<bool> requestBiometric() async {
    final ok = await KeyManager.requireBiometricUnlock();
    _biometricPassed = ok;
    notifyListeners();
    return ok;
  }

  Future<void> loadDossier() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      _error = 'Utilisateur non authentifié.';
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();

    await verifyAuditChain();
    final result = await _repo.fetchDossier(userId);

    _loading = false;
    result.fold(
      ok: (d) => _dossier = d,
      err: (e) => _error = e,
    );
    notifyListeners();
  }

  Future<void> verifyAuditChain() async {
    _chainIntact = await DatabaseHelper.verifyAuditChain();
    notifyListeners();
  }

  Stream<Dossier?> watchDossier() {
    final userId = SupabaseService.currentUserId ?? '';
    return _repo.watchDossier(userId);
  }
}
