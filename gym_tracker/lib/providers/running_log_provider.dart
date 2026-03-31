import 'package:flutter/foundation.dart';
import '../database/running_log_dao.dart';
import '../models/running_log.dart';

class RunningLogProvider extends ChangeNotifier {
  final RunningLogDao _dao;

  RunningLogProvider(this._dao);

  List<RunningLog> _allLogs = [];
  List<RunningLog> _recentLogs = [];
  bool _isLoading = false;
  String? _error;

  List<RunningLog> get allLogs => _allLogs;
  List<RunningLog> get recentLogs => _recentLogs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAllLogs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _allLogs = await _dao.getAll();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadRecentLogs({int limit = 5}) async {
    try {
      _recentLogs = await _dao.getRecent(limit);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<int> addLog(RunningLog log) async {
    try {
      final id = await _dao.insert(log);
      await loadAllLogs();
      await loadRecentLogs();
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return -1;
    }
  }

  Future<void> deleteLog(int id) async {
    try {
      await _dao.delete(id);
      await loadAllLogs();
      await loadRecentLogs();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
