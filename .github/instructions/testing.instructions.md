---
applyTo: "test/**/*.dart"
---

# Testing Conventions

## Setup
- Use `sqflite_common_ffi` for all database tests — initialize with `databaseFactoryFfi`
- Each test creates a fresh in-memory database: `openDatabase(inMemoryDatabasePath)`
- Run `PRAGMA foreign_keys = ON` before each test
- Use `setUp` / `tearDown` to create and close DB per test

## Database Tests (test/database/)
- One test file per DAO: `program_dao_test.dart`, `gym_log_dao_test.dart`, `running_log_dao_test.dart`
- Test every public DAO method: insert, getById, getAll, update, delete
- Test edge cases:
  - Insert with duplicate unique key (gym_log same day+program_day)
  - CASCADE delete (delete gym_log → entries deleted)
  - Get last 2 sessions for a program day (verify ordering and limit)
  - Empty results (no logs yet)
  - Foreign key violation (insert entry for non-existent log)

## Model Tests (test/models/)
- Test `fromMap` → `toMap` round-trip for every model class
- Test that `fromMap` handles all fields correctly including nullable ones
- Test with edge values: 0 reps, 0.0 weight, empty strings for text fields

## Widget Tests (test/widgets/)
- Test form validation: empty fields show error, valid input submits
- Test that save button is disabled during async operation
- Use `pumpWidget` with a `MaterialApp` wrapper and `ChangeNotifierProvider` for provider access
- Mock providers using a simple in-memory implementation, not mockito unless necessary

## Naming
- Test files mirror source files: `lib/database/program_dao.dart` → `test/database/program_dao_test.dart`
- Test names describe behavior: `test('should return last 2 gym logs ordered by date descending')`
- Group related tests with `group('ProgramDao', () { ... })`

## Running
```bash
flutter test                          # Run all tests
flutter test test/database/           # Run only DB tests
flutter test --coverage               # Generate coverage report
```
