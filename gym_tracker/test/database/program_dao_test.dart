import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';

import 'package:gym_tracker/database/database_helper.dart';
import 'package:gym_tracker/database/program_dao.dart';
import 'package:gym_tracker/models/program.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late ProgramDao dao;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await createAllTables(db);
    dao = ProgramDao(DatabaseHelper.forTest(db));
  });

  tearDown(() async {
    await db.close();
  });

  // --- Programs ---

  test('should insert and retrieve a program', () async {
    final program = Program(
      name: 'Push Pull Legs',
      createdAt: '2024-01-01T00:00:00',
    );

    final id = await dao.insertProgram(program);
    expect(id, greaterThan(0));

    final retrieved = await dao.getProgram(id);
    expect(retrieved, isNotNull);
    expect(retrieved!.id, id);
    expect(retrieved.name, 'Push Pull Legs');
    expect(retrieved.isActive, 0);
    expect(retrieved.createdAt, '2024-01-01T00:00:00');
  });

  test('should return null for non-existent program', () async {
    final result = await dao.getProgram(999);
    expect(result, isNull);
  });

  test('should return all programs ordered by created_at DESC', () async {
    await dao.insertProgram(Program(name: 'Oldest', createdAt: '2024-01-01'));
    await dao.insertProgram(Program(name: 'Middle', createdAt: '2024-06-01'));
    await dao.insertProgram(Program(name: 'Newest', createdAt: '2024-12-01'));

    final programs = await dao.getAllPrograms();
    expect(programs, hasLength(3));
    expect(programs[0].name, 'Newest');
    expect(programs[1].name, 'Middle');
    expect(programs[2].name, 'Oldest');
  });

  test('should return null when no active program exists', () async {
    await dao.insertProgram(Program(name: 'Inactive', createdAt: '2024-01-01'));
    final active = await dao.getActiveProgram();
    expect(active, isNull);
  });

  test('should get active program', () async {
    final id = await dao.insertProgram(
      Program(name: 'Active One', isActive: 1, createdAt: '2024-01-01'),
    );

    final active = await dao.getActiveProgram();
    expect(active, isNotNull);
    expect(active!.id, id);
    expect(active.name, 'Active One');
  });

  test('should set active program ensuring only one is active at a time', () async {
    final id1 = await dao.insertProgram(
      Program(name: 'Program A', isActive: 1, createdAt: '2024-01-01'),
    );
    final id2 = await dao.insertProgram(
      Program(name: 'Program B', createdAt: '2024-02-01'),
    );

    await dao.setActiveProgram(id2);

    final a = await dao.getProgram(id1);
    final b = await dao.getProgram(id2);
    expect(a!.isActive, 0);
    expect(b!.isActive, 1);

    final active = await dao.getActiveProgram();
    expect(active!.id, id2);
  });

  test('should update a program', () async {
    final id = await dao.insertProgram(
      Program(name: 'Original', createdAt: '2024-01-01'),
    );

    final rowsUpdated = await dao.updateProgram(
      Program(id: id, name: 'Updated', createdAt: '2024-01-01'),
    );
    expect(rowsUpdated, 1);

    final updated = await dao.getProgram(id);
    expect(updated!.name, 'Updated');
  });

  test('should delete a program', () async {
    final id = await dao.insertProgram(
      Program(name: 'To Delete', createdAt: '2024-01-01'),
    );

    final rowsDeleted = await dao.deleteProgram(id);
    expect(rowsDeleted, 1);

    final result = await dao.getProgram(id);
    expect(result, isNull);
  });

  test('should cascade delete days and exercises when program is deleted', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Cascade Test', createdAt: '2024-01-01'),
    );

    final dayId = await dao.insertDay(ProgramDay(
      programId: programId,
      dayName: 'Monday',
      label: 'Push',
      sortOrder: 0,
    ));

    await dao.insertExercise(ProgramExercise(
      programDayId: dayId,
      exerciseName: 'Bench Press',
      targetSets: 3,
      targetReps: '8-10',
      sortOrder: 0,
    ));

    await dao.deleteProgram(programId);

    final days = await dao.getDaysForProgram(programId);
    expect(days, isEmpty);

    final exercises = await dao.getExercisesForDay(dayId);
    expect(exercises, isEmpty);
  });

  // --- Program Days ---

  test('should insert and retrieve days for a program ordered by sort_order', () async {
    final programId = await dao.insertProgram(
      Program(name: 'PPL', createdAt: '2024-01-01'),
    );

    await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Wednesday', label: 'Legs', sortOrder: 2,
    ));
    await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Monday', label: 'Push', sortOrder: 0,
    ));
    await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Tuesday', label: 'Pull', sortOrder: 1,
    ));

    final days = await dao.getDaysForProgram(programId);
    expect(days, hasLength(3));
    expect(days[0].label, 'Push');
    expect(days[1].label, 'Pull');
    expect(days[2].label, 'Legs');
  });

  test('should retrieve a single day by id', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Test', createdAt: '2024-01-01'),
    );

    final dayId = await dao.insertDay(ProgramDay(
      programId: programId,
      dayName: 'Friday',
      label: 'Upper',
      sortOrder: 0,
      cardioNote: '10 min treadmill',
    ));

    final day = await dao.getDay(dayId);
    expect(day, isNotNull);
    expect(day!.dayName, 'Friday');
    expect(day.label, 'Upper');
    expect(day.cardioNote, '10 min treadmill');
  });

  test('should update a day', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Test', createdAt: '2024-01-01'),
    );

    final dayId = await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Monday', label: 'Push', sortOrder: 0,
    ));

    await dao.updateDay(ProgramDay(
      id: dayId,
      programId: programId,
      dayName: 'Monday',
      label: 'Push + Shoulders',
      sortOrder: 0,
    ));

    final updated = await dao.getDay(dayId);
    expect(updated!.label, 'Push + Shoulders');
  });

  test('should cascade delete exercises when day is deleted', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Test', createdAt: '2024-01-01'),
    );

    final dayId = await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Monday', label: 'Push', sortOrder: 0,
    ));

    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Bench Press',
      targetSets: 3, targetReps: '8-10', sortOrder: 0,
    ));
    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Shoulder Press',
      targetSets: 3, targetReps: '10-12', sortOrder: 1,
    ));

    await dao.deleteDay(dayId);

    final exercises = await dao.getExercisesForDay(dayId);
    expect(exercises, isEmpty);
  });

  // --- Program Exercises ---

  test('should insert and retrieve exercises for a day ordered by sort_order', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Test', createdAt: '2024-01-01'),
    );
    final dayId = await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Monday', label: 'Push', sortOrder: 0,
    ));

    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Flyes',
      targetSets: 3, targetReps: '12-15', restSeconds: 45, sortOrder: 2,
    ));
    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Bench Press',
      targetSets: 4, targetReps: '6-8', restSeconds: 120, sortOrder: 0,
    ));
    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Incline DB Press',
      targetSets: 3, targetReps: '8-10', sortOrder: 1,
    ));

    final exercises = await dao.getExercisesForDay(dayId);
    expect(exercises, hasLength(3));
    expect(exercises[0].exerciseName, 'Bench Press');
    expect(exercises[0].targetSets, 4);
    expect(exercises[0].targetReps, '6-8');
    expect(exercises[0].restSeconds, 120);
    expect(exercises[1].exerciseName, 'Incline DB Press');
    expect(exercises[1].restSeconds, 60); // default
    expect(exercises[2].exerciseName, 'Flyes');
  });

  test('should update an exercise', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Test', createdAt: '2024-01-01'),
    );
    final dayId = await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Monday', label: 'Push', sortOrder: 0,
    ));

    final exId = await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Bench Press',
      targetSets: 3, targetReps: '8-10', sortOrder: 0,
    ));

    await dao.updateExercise(ProgramExercise(
      id: exId, programDayId: dayId, exerciseName: 'Bench Press',
      targetSets: 5, targetReps: '5', restSeconds: 180, sortOrder: 0,
    ));

    final exercises = await dao.getExercisesForDay(dayId);
    expect(exercises.first.targetSets, 5);
    expect(exercises.first.targetReps, '5');
    expect(exercises.first.restSeconds, 180);
  });

  test('should delete a single exercise', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Test', createdAt: '2024-01-01'),
    );
    final dayId = await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Monday', label: 'Push', sortOrder: 0,
    ));

    final exId = await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Bench Press',
      targetSets: 3, targetReps: '8-10', sortOrder: 0,
    ));
    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Flyes',
      targetSets: 3, targetReps: '12', sortOrder: 1,
    ));

    await dao.deleteExercise(exId);

    final exercises = await dao.getExercisesForDay(dayId);
    expect(exercises, hasLength(1));
    expect(exercises.first.exerciseName, 'Flyes');
  });

  test('should delete all exercises for a day', () async {
    final programId = await dao.insertProgram(
      Program(name: 'Test', createdAt: '2024-01-01'),
    );
    final dayId = await dao.insertDay(ProgramDay(
      programId: programId, dayName: 'Monday', label: 'Push', sortOrder: 0,
    ));

    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Bench Press',
      targetSets: 3, targetReps: '8-10', sortOrder: 0,
    ));
    await dao.insertExercise(ProgramExercise(
      programDayId: dayId, exerciseName: 'Flyes',
      targetSets: 3, targetReps: '12', sortOrder: 1,
    ));

    await dao.deleteExercisesForDay(dayId);

    final exercises = await dao.getExercisesForDay(dayId);
    expect(exercises, isEmpty);
  });
}
