import 'package:sqflite/sqflite.dart';
import '../models/running_log.dart';
import 'database_helper.dart';

class RunningLogDao {
  final DatabaseHelper _dbHelper;

  RunningLogDao(this._dbHelper);

  Future<Database> get _db => _dbHelper.database;

  Future<int> insert(RunningLog log) async {
    final db = await _db;
    return await db.insert('running_logs', log.toMap());
  }

  Future<List<RunningLog>> getAll() async {
    final db = await _db;
    final maps = await db.query('running_logs', orderBy: 'date DESC');
    return maps.map((m) => RunningLog.fromMap(m)).toList();
  }

  Future<List<RunningLog>> getRecent(int limit) async {
    final db = await _db;
    final maps = await db.query('running_logs', orderBy: 'date DESC, id DESC', limit: limit);
    return maps.map((m) => RunningLog.fromMap(m)).toList();
  }

  Future<RunningLog?> getById(int id) async {
    final db = await _db;
    final maps = await db.query('running_logs', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return RunningLog.fromMap(maps.first);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return await db.delete('running_logs', where: 'id = ?', whereArgs: [id]);
  }
}
