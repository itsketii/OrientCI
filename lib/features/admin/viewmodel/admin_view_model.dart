import 'package:flutter/foundation.dart';
import '../../../core/firebase/audit_service.dart';

class AdminViewModel extends ChangeNotifier {
  List<Map<String, dynamic>> _auditLogs = [];
  bool _loading = false;
  String? _error;

  List<Map<String, dynamic>> get auditLogs => List.unmodifiable(_auditLogs);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadAuditLogs() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _auditLogs = await AuditService.recent(limit: 100);
    } catch (e) {
      _error = 'Impossible de charger les journaux : ${e.toString()}';
    }

    _loading = false;
    notifyListeners();
  }
}
