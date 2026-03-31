import 'package:sqflite/sqflite.dart';
import '../models/gym_log.dart';
import 'database_helper.dart';

class GymLogDao {
  final DatabaseHelper _dbHelper;

  GymLogDao(this._dbHelper);

  Future<Database> get _db => _dbHelper.database;

  Future<int> saveLog(GymLog log, List<GymLogEntry> entries) async {
    final db = await _db;
    return await db.transaction((txn) async {
      // Delete existing log for same day + program_day (cascade deletes entries)
      await txn.delete(
        'gym_logs',
        where: 'program_day_id = ? AND date = ?',
        whereArgs: [log.programDayId, log.date],
      );

      final logId = await txn.insert('gym_logs', log.toMap());

      for (final entry in entries) {
        await txn.insert('gym_log_entries', {
          'gym_log_id': logId,
          'exercise_name': entry.exerciseName,
          'set_number': entry.setNumber,
          'reps': entry.reps,
          'weight_kg': entry.weightKg,
        });
      }

      return logId;
    });
  }

  Future<GymLog?> getLogWithEntries(int logId) async {
    final db = await _db;
    final logMaps = await db.query('gym_logs', where: 'id = ?', whereArgs: [logId]);
    if (logMaps.isEmpty) return null;

    final entryMaps = await db.query(
      'gym_log_entries',
      where: 'gym_log_id = ?',
      whereArgs: [logId],
      orderBy: 'exercise_name ASC, set_number ASC',
    );
    final entries = entryMaps.map((m) => GymLogEntry.fromMap(m)).toList();

    return GymLog.fromMap(logMaps.first, entries);
  }

  Future<List<GymLog>> getLastNSessionsForDay(int programDayId, int n) async {
    final db = await _db;
    final logMaps = await db.query(
      'gym_logs',
      where: 'program_day_id = ?',
      whereArgs: [programDayId],
      orderBy: 'date DESC',
      limit: n,
    );

    final result = <GymLog>[];
    for (final logMap in logMaps) {
      final logId = logMap['id'] as int;
      final entryMaps = await db.query(
        'gym_log_entries',
        where: 'gym_log_id = ?',
        whereArgs: [logId],
        orderBy: 'exercise_name ASC, set_number ASC',
      );
      final entries = entryMaps.map((m) => GymLogEntry.fromMap(m)).toList();
      result.add(GymLog.fromMap(logMap, entries));
    }

    return result;
  }

  Future<GymLog?> getLogForDayAndDate(int programDayId, String date) async {
    final db = await _db;
    final maps = await db.query(
      'gym_logs',
      where: 'program_day_id = ? AND date = ?',
      whereArgs: [programDayId, date],
    );
    if (maps.isEmpty) return null;
    return GymLog.fromMap(maps.first);
  }

  Future<List<GymLog>> getAllLogs() async {
    final db = await _db;
    final logMaps = await db.query('gym_logs', orderBy: 'date DESC');

    final result = <GymLog>[];
    for (final logMap in logMaps) {
      final logId = logMap['id'] as int;
      final entryMaps = await db.query(
        'gym_log_entries',
        where: 'gym_log_id = ?',
        whereArgs: [logId],
        orderBy: 'exercise_name ASC, set_number ASC',
      );
      final entries = entryMaps.map((m) => GymLogEntry.fromMap(m)).toList();
      result.add(GymLog.fromMap(logMap, entries));
    }

    return result;
  }

  Future<int> deleteLog(int id) async {
    final db = await _db;
    return await db.delete('gym_logs', where: 'id = ?', whereArgs: [id]);
  }
}
