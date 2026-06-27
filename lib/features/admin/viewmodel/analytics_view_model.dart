import 'package:flutter/foundation.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../../../domain/models/analytics.dart';

class AnalyticsViewModel extends ChangeNotifier {
  final AnalyticsRepository _repo;
  AnalyticsViewModel(this._repo);

  Analytics? _analytics;
  bool _loading = false;
  String? _error;

  Analytics? get analytics => _analytics;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.fetch();
    _loading = false;
    result.fold(ok: (a) => _analytics = a, err: (e) => _error = e);
    notifyListeners();
  }
}
