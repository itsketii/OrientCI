import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/score_repository.dart';
import '../../../domain/models/score_ia.dart';

class RecommendationsViewModel extends ChangeNotifier {
  final ScoreRepository _repo;
  RecommendationsViewModel(this._repo);

  List<ScoreIA> _recommendations = [];
  bool _loading = false;
  String? _error;

  List<ScoreIA> get recommendations => List.unmodifiable(_recommendations);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repo.fetchRecommendations();
    _loading = false;
    result.fold(
      ok: (list) => _recommendations = list,
      err: (e) => _error = e,
    );
    notifyListeners();
  }
}
