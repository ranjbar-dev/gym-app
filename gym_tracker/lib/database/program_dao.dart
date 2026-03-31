import 'package:sqflite/sqflite.dart';
import '../models/program.dart';
import 'database_helper.dart';

class ProgramDao {
  final DatabaseHelper _dbHelper;

  ProgramDao(this._dbHelper);

  Future<Database> get _db => _dbHelper.database;

  // --- Programs ---

  Future<int> insertProgram(Program program) async {
    final db = await _db;
    return await db.insert('programs', program.toMap());
  }

  Future<List<Program>> getAllPrograms() async {
    final db = await _db;
    final maps = await db.query('programs', orderBy: 'created_at DESC');
    return maps.map((m) => Program.fromMap(m)).toList();
  }

  Future<Program?> getProgram(int id) async {
    final db = await _db;
    final maps = await db.query('programs', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Program.fromMap(maps.first);
  }

  Future<Program?> getActiveProgram() async {
    final db = await _db;
    final maps = await db.query('programs', where: 'is_active = 1', limit: 1);
    if (maps.isEmpty) return null;
    return Program.fromMap(maps.first);
  }

  Future<void> setActiveProgram(int programId) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.rawUpdate('UPDATE programs SET is_active = 0 WHERE is_active = 1');
      await txn.rawUpdate('UPDATE programs SET is_active = 1 WHERE id = ?', [programId]);
    });
  }

  Future<int> updateProgram(Program program) async {
    final db = await _db;
    return await db.update('programs', program.toMap(), where: 'id = ?', whereArgs: [program.id]);
  }

  Future<int> deleteProgram(int id) async {
    final db = await _db;
    return await db.delete('programs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Program Days ---

  Future<int> insertDay(ProgramDay day) async {
    final db = await _db;
    return await db.insert('program_days', day.toMap());
  }

  Future<List<ProgramDay>> getDaysForProgram(int programId) async {
    final db = await _db;
    final maps = await db.query(
      'program_days',
      where: 'program_id = ?',
      whereArgs: [programId],
      orderBy: 'sort_order ASC',
    );
    return maps.map((m) => ProgramDay.fromMap(m)).toList();
  }

  Future<ProgramDay?> getDay(int id) async {
    final db = await _db;
    final maps = await db.query('program_days', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return ProgramDay.fromMap(maps.first);
  }

  Future<int> updateDay(ProgramDay day) async {
    final db = await _db;
    return await db.update('program_days', day.toMap(), where: 'id = ?', whereArgs: [day.id]);
  }

  Future<int> deleteDay(int id) async {
    final db = await _db;
    return await db.delete('program_days', where: 'id = ?', whereArgs: [id]);
  }

  // --- Program Exercises ---

  Future<int> insertExercise(ProgramExercise exercise) async {
    final db = await _db;
    return await db.insert('program_exercises', exercise.toMap());
  }

  Future<List<ProgramExercise>> getExercisesForDay(int programDayId) async {
    final db = await _db;
    final maps = await db.query(
      'program_exercises',
      where: 'program_day_id = ?',
      whereArgs: [programDayId],
      orderBy: 'sort_order ASC',
    );
    return maps.map((m) => ProgramExercise.fromMap(m)).toList();
  }

  Future<int> updateExercise(ProgramExercise exercise) async {
    final db = await _db;
    return await db.update('program_exercises', exercise.toMap(), where: 'id = ?', whereArgs: [exercise.id]);
  }

  Future<int> deleteExercise(int id) async {
    final db = await _db;
    return await db.delete('program_exercises', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteExercisesForDay(int programDayId) async {
    final db = await _db;
    await db.delete('program_exercises', where: 'program_day_id = ?', whereArgs: [programDayId]);
  }
}
