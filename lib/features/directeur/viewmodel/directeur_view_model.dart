import 'package:flutter/foundation.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/poste_repository.dart';
import '../../../domain/models/poste_vacant.dart';

class DirecteurViewModel extends ChangeNotifier {
  final PosteRepository _repo;
  DirecteurViewModel(this._repo);

  List<PosteVacant> _postes = [];
  bool _loading = false;
  bool _submitting = false;
  String? _error;

  List<PosteVacant> get postes => List.unmodifiable(_postes);
  bool get loading => _loading;
  bool get submitting => _submitting;
  String? get error => _error;

  int get nbEnAttente => _postes.where((p) => p.statutValidation == 'en_attente').length;
  int get nbValides => _postes.where((p) => p.statutValidation == 'valide').length;
  int get nbRejetes => _postes.where((p) => p.statutValidation == 'rejete').length;

  Future<void> loadMesPostes() async {
    final matricule = FirebaseService.currentMatricule;
    if (matricule == null) return;
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repo.fetchPostesDeclaresPar(matricule);
    _loading = false;
    result.fold(ok: (l) => _postes = l, err: (e) => _error = e);
    notifyListeners();
  }

  Future<bool> declarerPoste(PosteVacant poste) async {
    _submitting = true;
    notifyListeners();
    final result = await _repo.declarerPoste(poste);
    _submitting = false;
    if (result.isErr) _error = result.error;
    notifyListeners();
    return result.isOk;
  }
}
