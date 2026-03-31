---
applyTo: "lib/database/**/*.dart"
---

# Database Layer Conventions

## DatabaseHelper (Singleton)
- Single instance via `DatabaseHelper.instance`
- Opens DB with `PRAGMA foreign_keys = ON` on every connection
- `onCreate` creates all 6 tables in one transaction
- `onUpgrade` handles migrations by version number — never drop and recreate
- DB file name: `gym_tracker.db`
- DB version starts at 1

## Table Definitions

```sql
CREATE TABLE programs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL
);

CREATE TABLE program_days (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  program_id INTEGER NOT NULL,
  day_name TEXT NOT NULL,
  label TEXT NOT NULL,
  sort_order INTEGER NOT NULL,
  cardio_note TEXT,
  FOREIGN KEY (program_id) REFERENCES programs(id) ON DELETE CASCADE
);

CREATE TABLE program_exercises (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  program_day_id INTEGER NOT NULL,
  exercise_name TEXT NOT NULL,
  target_sets INTEGER NOT NULL,
  target_reps TEXT NOT NULL,
  rest_seconds INTEGER NOT NULL DEFAULT 60,
  sort_order INTEGER NOT NULL,
  FOREIGN KEY (program_day_id) REFERENCES program_days(id) ON DELETE CASCADE
);

CREATE TABLE gym_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  program_day_id INTEGER NOT NULL,
  date TEXT NOT NULL,
  UNIQUE(program_day_id, date),
  FOREIGN KEY (program_day_id) REFERENCES program_days(id)
);

CREATE TABLE gym_log_entries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  gym_log_id INTEGER NOT NULL,
  exercise_name TEXT NOT NULL,
  set_number INTEGER NOT NULL,
  reps INTEGER NOT NULL,
  weight_kg REAL NOT NULL,
  FOREIGN KEY (gym_log_id) REFERENCES gym_logs(id) ON DELETE CASCADE
);

CREATE TABLE running_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT NOT NULL,
  distance_km REAL NOT NULL,
  duration_minutes INTEGER NOT NULL,
  calories INTEGER NOT NULL
);
```

## DAO Rules
- One DAO per domain: `ProgramDao`, `GymLogDao`, `RunningLogDao`
- Every DAO method receives the database instance from `DatabaseHelper`
- Use `db.insert(..., conflictAlgorithm: ConflictAlgorithm.replace)` for upsert scenarios
- For gym log overwrite: delete existing log + entries first (CASCADE handles entries), then insert new
- "Last 2 sessions" query: `SELECT * FROM gym_logs WHERE program_day_id = ? ORDER BY date DESC LIMIT 2`
- Always join `gym_log_entries` when returning full session data
- Return empty lists, never null

## Testing
- Use `sqflite_common_ffi` with `databaseFactory = databaseFactoryFfi` for in-memory tests
- Each test gets a fresh in-memory database
- Test CRUD for every table
- Test CASCADE DELETE behavior (delete gym_log → entries gone)
- Test UNIQUE constraint on gym_logs (program_day_id, date)
