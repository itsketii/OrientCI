import 'package:flutter/foundation.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/utils/result.dart';
import '../../../data/repositories/poste_repository.dart';
import '../../../domain/models/poste_vacant.dart';

class ValidationViewModel extends ChangeNotifier {
  final PosteRepository _repo;
  ValidationViewModel(this._repo);

  List<PosteVacant> _file = [];
  bool _loading = false;
  String? _error;
  String? _processingId;

  List<PosteVacant> get file => List.unmodifiable(_file);
  bool get loading => _loading;
  String? get error => _error;
  bool isProcessing(String id) => _processingId == id;

  Future<void> loadFile() async {
    final circonscription = FirebaseService.currentCirconscription;
    if (circonscription == null) {
      _error = 'Aucune circonscription associée à ce compte.';
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await _repo.fetchFileValidation(circonscription);
    _loading = false;
    result.fold(ok: (l) => _file = l, err: (e) => _error = e);
    notifyListeners();
  }

  Future<bool> decider({required String posteId, required bool approuve, String? commentaire}) async {
    _processingId = posteId;
    notifyListeners();

    final result = await _repo.validerPoste(posteId: posteId, approuve: approuve, commentaire: commentaire);

    _processingId = null;
    if (result.isOk) {
      _file = _file.where((p) => p.id != posteId).toList();
    } else {
      _error = result.error;
    }
    notifyListeners();
    return result.isOk;
  }
}
