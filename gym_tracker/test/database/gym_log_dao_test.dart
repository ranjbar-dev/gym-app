import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';

import 'package:gym_tracker/database/database_helper.dart';
import 'package:gym_tracker/database/gym_log_dao.dart';
import 'package:gym_tracker/models/gym_log.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late GymLogDao dao;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await createAllTables(db);
    dao = GymLogDao(DatabaseHelper.forTest(db));
  });

  tearDown(() async {
    await db.close();
  });

  /// Inserts a program and day so gym_logs FK is satisfied.
  /// Returns the program_day id.
  Future<int> insertProgramDay() async {
    final programId = await db.insert('programs', {
      'name': 'Test Program',
      'is_active': 0,
      'created_at': '2024-01-01',
    });
    return await db.insert('program_days', {
      'program_id': programId,
      'day_name': 'Monday',
      'label': 'Push',
      'sort_order': 0,
    });
  }

  test('should save a gym log with entries', () async {
    final dayId = await insertProgramDay();

    final log = GymLog(programDayId: dayId, date: '2024-06-15');
    final entries = [
      GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 1, reps: 10, weightKg: 60.0),
      GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 2, reps: 8, weightKg: 65.0),
    ];

    final logId = await dao.saveLog(log, entries);
    expect(logId, greaterThan(0));

    final retrieved = await dao.getLogWithEntries(logId);
    expect(retrieved, isNotNull);
    expect(retrieved!.programDayId, dayId);
    expect(retrieved.date, '2024-06-15');
    expect(retrieved.entries, hasLength(2));
  });

  test('should overwrite existing log for same day and program_day', () async {
    final dayId = await insertProgramDay();

    final log = GymLog(programDayId: dayId, date: '2024-06-15');
    final originalEntries = [
      GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 1, reps: 10, weightKg: 60.0),
    ];

    await dao.saveLog(log, originalEntries);

    // Save again for the same day+programDay with different entries
    final newEntries = [
      GymLogEntry(gymLogId: 0, exerciseName: 'Squat', setNumber: 1, reps: 5, weightKg: 100.0),
      GymLogEntry(gymLogId: 0, exerciseName: 'Squat', setNumber: 2, reps: 5, weightKg: 105.0),
      GymLogEntry(gymLogId: 0, exerciseName: 'Squat', setNumber: 3, reps: 5, weightKg: 110.0),
    ];

    final newLogId = await dao.saveLog(log, newEntries);

    // Should only be one log for that day+programDay
    final allLogs = await dao.getAllLogs();
    expect(allLogs, hasLength(1));
    expect(allLogs.first.id, newLogId);
    expect(allLogs.first.entries, hasLength(3));
    expect(allLogs.first.entries.first.exerciseName, 'Squat');
  });

  test('should get log with entries in correct order', () async {
    final dayId = await insertProgramDay();

    final entries = [
      GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 2, reps: 8, weightKg: 65.0),
      GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 1, reps: 10, weightKg: 60.0),
      GymLogEntry(gymLogId: 0, exerciseName: 'Arm Curl', setNumber: 1, reps: 12, weightKg: 15.0),
    ];

    final logId = await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-15'),
      entries,
    );

    final retrieved = await dao.getLogWithEntries(logId);
    // Ordered by exercise_name ASC, set_number ASC
    expect(retrieved!.entries[0].exerciseName, 'Arm Curl');
    expect(retrieved.entries[1].exerciseName, 'Bench Press');
    expect(retrieved.entries[1].setNumber, 1);
    expect(retrieved.entries[2].exerciseName, 'Bench Press');
    expect(retrieved.entries[2].setNumber, 2);
  });

  test('should return null for non-existent log', () async {
    final result = await dao.getLogWithEntries(999);
    expect(result, isNull);
  });

  test('should return last 2 gym logs ordered by date descending', () async {
    final dayId = await insertProgramDay();

    await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-01'),
      [GymLogEntry(gymLogId: 0, exerciseName: 'A', setNumber: 1, reps: 10, weightKg: 50)],
    );
    await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-10'),
      [GymLogEntry(gymLogId: 0, exerciseName: 'A', setNumber: 1, reps: 10, weightKg: 55)],
    );
    await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-20'),
      [GymLogEntry(gymLogId: 0, exerciseName: 'A', setNumber: 1, reps: 10, weightKg: 60)],
    );

    final last2 = await dao.getLastNSessionsForDay(dayId, 2);
    expect(last2, hasLength(2));
    expect(last2[0].date, '2024-06-20');
    expect(last2[1].date, '2024-06-10');
    // Each log should include its entries
    expect(last2[0].entries, hasLength(1));
  });

  test('should get log for specific day and date', () async {
    final dayId = await insertProgramDay();

    await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-15'),
      [GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 1, reps: 10, weightKg: 60)],
    );

    final result = await dao.getLogForDayAndDate(dayId, '2024-06-15');
    expect(result, isNotNull);
    expect(result!.programDayId, dayId);
    expect(result.date, '2024-06-15');
  });

  test('should return null when no log for day and date', () async {
    final dayId = await insertProgramDay();
    final result = await dao.getLogForDayAndDate(dayId, '2024-06-15');
    expect(result, isNull);
  });

  test('should get all logs ordered by date descending', () async {
    final dayId = await insertProgramDay();

    await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-01'),
      [GymLogEntry(gymLogId: 0, exerciseName: 'A', setNumber: 1, reps: 10, weightKg: 50)],
    );
    await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-20'),
      [GymLogEntry(gymLogId: 0, exerciseName: 'B', setNumber: 1, reps: 10, weightKg: 60)],
    );

    final all = await dao.getAllLogs();
    expect(all, hasLength(2));
    expect(all[0].date, '2024-06-20');
    expect(all[1].date, '2024-06-01');
  });

  test('should cascade delete entries when log is deleted', () async {
    final dayId = await insertProgramDay();

    final logId = await dao.saveLog(
      GymLog(programDayId: dayId, date: '2024-06-15'),
      [
        GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 1, reps: 10, weightKg: 60),
        GymLogEntry(gymLogId: 0, exerciseName: 'Bench Press', setNumber: 2, reps: 8, weightKg: 65),
      ],
    );

    await dao.deleteLog(logId);

    final entryRows = await db.query('gym_log_entries', where: 'gym_log_id = ?', whereArgs: [logId]);
    expect(entryRows, isEmpty);
  });

  test('should return empty list when no logs exist', () async {
    final all = await dao.getAllLogs();
    expect(all, isEmpty);
  });
}
