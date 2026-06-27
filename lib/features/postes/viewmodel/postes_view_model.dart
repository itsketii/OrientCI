import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/poste_repository.dart';
import '../../../domain/models/poste_vacant.dart';

class PostesViewModel extends ChangeNotifier {
  final PosteRepository _repo;

  PostesViewModel(this._repo);

  List<PosteVacant> _postes = [];
  bool _loading = false;
  String? _error;
  bool _submitting = false;

  List<PosteVacant> get postes => List.unmodifiable(_postes);
  bool get loading => _loading;
  String? get error => _error;
  bool get submitting => _submitting;

  Future<void> loadPostes() async {
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repo.fetchPostes();

    _loading = false;
    result.fold(
      ok: (list) => _postes = list,
      err: (e) => _error = e,
    );
    notifyListeners();
  }

  Future<bool> declarerPoste(PosteVacant poste) async {
    _submitting = true;
    _error = null;
    notifyListeners();

    final result = await _repo.declarerPoste(poste);

    _submitting = false;
    if (result.isErr) _error = result.error;
    notifyListeners();
    return result.isOk;
  }
}
