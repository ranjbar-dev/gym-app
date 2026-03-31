import 'package:flutter/foundation.dart';
import '../database/program_dao.dart';
import '../models/program.dart';

class ProgramProvider extends ChangeNotifier {
  final ProgramDao _dao;

  ProgramProvider(this._dao);

  List<Program> _programs = [];
  Program? _activeProgram;
  List<ProgramDay> _days = [];
  List<ProgramExercise> _exercises = [];
  bool _isLoading = false;
  String? _error;

  List<Program> get programs => _programs;
  Program? get activeProgram => _activeProgram;
  List<ProgramDay> get days => _days;
  List<ProgramExercise> get exercises => _exercises;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPrograms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _programs = await _dao.getAllPrograms();
      _activeProgram = await _dao.getActiveProgram();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadActiveProgram() async {
    try {
      _activeProgram = await _dao.getActiveProgram();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<int> createProgram(Program program) async {
    try {
      final id = await _dao.insertProgram(program);
      await loadPrograms();
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return -1;
    }
  }

  Future<void> updateProgram(Program program) async {
    try {
      await _dao.updateProgram(program);
      await loadPrograms();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteProgram(int id) async {
    try {
      await _dao.deleteProgram(id);
      await loadPrograms();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> setActiveProgram(int programId) async {
    try {
      await _dao.setActiveProgram(programId);
      await loadPrograms();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadDaysForProgram(int programId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _days = await _dao.getDaysForProgram(programId);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<int> createDay(ProgramDay day) async {
    try {
      final id = await _dao.insertDay(day);
      await loadDaysForProgram(day.programId);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return -1;
    }
  }

  Future<void> updateDay(ProgramDay day) async {
    try {
      await _dao.updateDay(day);
      await loadDaysForProgram(day.programId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteDay(int id, int programId) async {
    try {
      await _dao.deleteDay(id);
      await loadDaysForProgram(programId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadExercisesForDay(int programDayId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _exercises = await _dao.getExercisesForDay(programDayId);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<int> createExercise(ProgramExercise exercise) async {
    try {
      final id = await _dao.insertExercise(exercise);
      await loadExercisesForDay(exercise.programDayId);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return -1;
    }
  }

  Future<void> updateExercise(ProgramExercise exercise) async {
    try {
      await _dao.updateExercise(exercise);
      await loadExercisesForDay(exercise.programDayId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteExercise(int id, int programDayId) async {
    try {
      await _dao.deleteExercise(id);
      await loadExercisesForDay(programDayId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
