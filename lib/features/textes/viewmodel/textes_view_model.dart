import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/textes_repository.dart';
import '../../../domain/models/texte_officiel.dart';

class TextesViewModel extends ChangeNotifier {
  final TextesRepository _repo;
  TextesViewModel(this._repo);

  List<TexteOfficiel> _textes = [];
  bool _loading = false;
  String? _error;

  List<TexteOfficiel> get textes => List.unmodifiable(_textes);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.fetchTextes();
    _loading = false;
    result.fold(ok: (l) => _textes = l, err: (e) => _error = e);
    notifyListeners();
  }
}
