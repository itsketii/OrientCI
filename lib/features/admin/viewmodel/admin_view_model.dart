import 'package:flutter/foundation.dart';
import '../../../data/local/database_helper.dart';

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
      final db = await DatabaseHelper.instance();
      final rows = await db.query(
        'audit_log',
        orderBy: 'seq DESC',
        limit: 100,
      );
      _auditLogs = rows.cast<Map<String, dynamic>>();
    } catch (e) {
      _error = 'Impossible de charger les journaux : ${e.toString()}';
    }

    _loading = false;
    notifyListeners();
  }
}
