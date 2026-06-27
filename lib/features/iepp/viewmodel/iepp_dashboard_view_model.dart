import 'package:flutter/foundation.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/poste_repository.dart';

class IeppDashboardViewModel extends ChangeNotifier {
  final PosteRepository _repo;
  IeppDashboardViewModel(this._repo);

  Map<String, int> _stats = {'en_attente': 0, 'valide': 0, 'rejete': 0};
  bool _loading = false;
  String? _error;

  Map<String, int> get stats => _stats;
  bool get loading => _loading;
  String? get error => _error;
  int get enAttente => _stats['en_attente'] ?? 0;
  int get valides => _stats['valide'] ?? 0;
  int get rejetes => _stats['rejete'] ?? 0;
  int get total => enAttente + valides + rejetes;

  Future<void> load() async {
    final circonscription = FirebaseService.currentCirconscription;
    if (circonscription == null) {
      _error = 'Aucune circonscription associée à ce compte.';
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repo.fetchStatsByCirconscription(circonscription);
    _loading = false;
    result.fold(ok: (s) => _stats = s, err: (e) => _error = e);
    notifyListeners();
  }
}
