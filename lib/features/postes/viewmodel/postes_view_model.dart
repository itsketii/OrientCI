import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/poste_repository.dart';
import '../../../domain/models/poste_vacant.dart';

/// Espace enseignant — ne montre jamais que les postes déjà validés
/// par l'IEPP/DRENA (voir PosteRepository.fetchPostesValides).
class PostesViewModel extends ChangeNotifier {
  final PosteRepository _repo;
  PostesViewModel(this._repo);

  List<PosteVacant> _postes = [];
  bool _loading = false;
  String? _error;

  List<PosteVacant> get postes => List.unmodifiable(_postes);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadPostes() async {
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repo.fetchPostesValides();

    _loading = false;
    result.fold(
      ok: (list) => _postes = list,
      err: (e) => _error = e,
    );
    notifyListeners();
  }
}
