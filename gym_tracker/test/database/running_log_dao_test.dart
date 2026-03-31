import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';

import 'package:gym_tracker/database/database_helper.dart';
import 'package:gym_tracker/database/running_log_dao.dart';
import 'package:gym_tracker/models/running_log.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late RunningLogDao dao;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await createAllTables(db);
    dao = RunningLogDao(DatabaseHelper.forTest(db));
  });

  tearDown(() async {
    await db.close();
  });

  test('should insert a running log and retrieve by id', () async {
    final log = RunningLog(
      date: '2024-06-15',
      distanceKm: 5.0,
      durationMinutes: 30,
      calories: 350,
    );

    final id = await dao.insert(log);
    expect(id, greaterThan(0));

    final retrieved = await dao.getById(id);
    expect(retrieved, isNotNull);
    expect(retrieved!.id, id);
    expect(retrieved.date, '2024-06-15');
    expect(retrieved.distanceKm, 5.0);
    expect(retrieved.durationMinutes, 30);
    expect(retrieved.calories, 350);
  });

  test('should return null for non-existent id', () async {
    final result = await dao.getById(999);
    expect(result, isNull);
  });

  test('should get all running logs ordered by date descending', () async {
    await dao.insert(RunningLog(date: '2024-06-01', distanceKm: 3.0, durationMinutes: 20, calories: 200));
    await dao.insert(RunningLog(date: '2024-06-15', distanceKm: 5.0, durationMinutes: 30, calories: 350));
    await dao.insert(RunningLog(date: '2024-06-10', distanceKm: 10.0, durationMinutes: 55, calories: 700));

    final all = await dao.getAll();
    expect(all, hasLength(3));
    expect(all[0].date, '2024-06-15');
    expect(all[1].date, '2024-06-10');
    expect(all[2].date, '2024-06-01');
  });

  test('should get recent running logs with limit', () async {
    await dao.insert(RunningLog(date: '2024-06-01', distanceKm: 3.0, durationMinutes: 20, calories: 200));
    await dao.insert(RunningLog(date: '2024-06-10', distanceKm: 5.0, durationMinutes: 30, calories: 350));
    await dao.insert(RunningLog(date: '2024-06-20', distanceKm: 7.0, durationMinutes: 40, calories: 500));
    await dao.insert(RunningLog(date: '2024-06-25', distanceKm: 10.0, durationMinutes: 55, calories: 700));

    final recent = await dao.getRecent(2);
    expect(recent, hasLength(2));
    expect(recent[0].date, '2024-06-25');
    expect(recent[1].date, '2024-06-20');
  });

  test('should delete a running log', () async {
    final id = await dao.insert(
      RunningLog(date: '2024-06-15', distanceKm: 5.0, durationMinutes: 30, calories: 350),
    );

    final rowsDeleted = await dao.delete(id);
    expect(rowsDeleted, 1);

    final result = await dao.getById(id);
    expect(result, isNull);
  });

  test('should allow multiple logs on the same day', () async {
    await dao.insert(RunningLog(date: '2024-06-15', distanceKm: 3.0, durationMinutes: 18, calories: 200));
    await dao.insert(RunningLog(date: '2024-06-15', distanceKm: 5.0, durationMinutes: 30, calories: 350));

    final all = await dao.getAll();
    expect(all, hasLength(2));
    expect(all[0].date, '2024-06-15');
    expect(all[1].date, '2024-06-15');
  });

  test('should return empty list when no running logs exist', () async {
    final all = await dao.getAll();
    expect(all, isEmpty);

    final recent = await dao.getRecent(5);
    expect(recent, isEmpty);
  });
}
