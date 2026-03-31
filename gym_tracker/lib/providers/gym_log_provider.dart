import 'package:flutter/foundation.dart';
import '../database/gym_log_dao.dart';
import '../models/gym_log.dart';

class GymLogProvider extends ChangeNotifier {
  final GymLogDao _dao;

  GymLogProvider(this._dao);

  List<GymLog> _allLogs = [];
  List<GymLog> _lastSessions = [];
  GymLog? _currentLog;
  bool _isLoading = false;
  String? _error;

  List<GymLog> get allLogs => _allLogs;
  List<GymLog> get lastSessions => _lastSessions;
  GymLog? get currentLog => _currentLog;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAllLogs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _allLogs = await _dao.getAllLogs();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadLastSessionsForDay(int programDayId, {int count = 2}) async {
    try {
      _lastSessions = await _dao.getLastNSessionsForDay(programDayId, count);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<int> saveLog(GymLog log, List<GymLogEntry> entries) async {
    try {
      final id = await _dao.saveLog(log, entries);
      await loadAllLogs();
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return -1;
    }
  }

  Future<bool> logExistsForDayAndDate(int programDayId, String date) async {
    try {
      final log = await _dao.getLogForDayAndDate(programDayId, date);
      return log != null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadLogWithEntries(int logId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentLog = await _dao.getLogWithEntries(logId);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteLog(int id) async {
    try {
      await _dao.deleteLog(id);
      await loadAllLogs();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
