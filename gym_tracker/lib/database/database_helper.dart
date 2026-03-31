import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  final Database? _testDb;

  DatabaseHelper._init() : _testDb = null;

  @visibleForTesting
  DatabaseHelper.forTest(Database db) : _testDb = db;

  Future<Database> get database async {
    if (_testDb case final db?) return db;
    if (_database != null) return _database!;
    _database = await _initDB('gym_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    await db.execute('''
      CREATE TABLE programs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE program_days (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        program_id INTEGER NOT NULL,
        day_name TEXT NOT NULL,
        label TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        cardio_note TEXT,
        FOREIGN KEY (program_id) REFERENCES programs(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE program_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        program_day_id INTEGER NOT NULL,
        exercise_name TEXT NOT NULL,
        target_sets INTEGER NOT NULL,
        target_reps TEXT NOT NULL,
        rest_seconds INTEGER NOT NULL DEFAULT 60,
        sort_order INTEGER NOT NULL,
        FOREIGN KEY (program_day_id) REFERENCES program_days(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE gym_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        program_day_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        UNIQUE(program_day_id, date),
        FOREIGN KEY (program_day_id) REFERENCES program_days(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE gym_log_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gym_log_id INTEGER NOT NULL,
        exercise_name TEXT NOT NULL,
        set_number INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        weight_kg REAL NOT NULL,
        FOREIGN KEY (gym_log_id) REFERENCES gym_logs(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE running_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        distance_km REAL NOT NULL,
        duration_minutes INTEGER NOT NULL,
        calories INTEGER NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
