import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/score_repository.dart';
import '../../../domain/models/score_ia.dart';

class ScoreViewModel extends ChangeNotifier {
  final ScoreRepository _repo;

  ScoreViewModel(this._repo);

  ScoreIA? _score;
  bool _loading = false;
  String? _error;

  ScoreIA? get score => _score;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadScore(String posteId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repo.fetchScore(posteId);

    _loading = false;
    result.fold(
      ok: (s) => _score = s,
      err: (e) => _error = e,
    );
    notifyListeners();
  }
}
