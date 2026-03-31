# GymTracker — Copilot Instructions

## What This Project Is

A minimal offline Android fitness tracker built with Flutter. Tracks gym workouts
(sets/reps/weight per exercise) and running sessions (km/min/calories). SQLite storage,
CSV export, English only, single user. No cloud, no auth, no profiles.

## Read Before Coding

The full specification lives in `PRD.md` at the project root. It contains:
- All feature specs (F1–F5)
- Complete SQLite schema (6 tables)
- Screen inventory (9 screens)
- Decision log explaining every design choice

**Do not add features, screens, or tables not defined in the PRD.**

## Stack & Dependencies

```yaml
# pubspec.yaml core dependencies
dependencies:
  flutter: sdk
  sqflite: ^2.3.0          # SQLite
  path: ^1.8.0             # DB path resolution
  provider: ^6.1.0         # State management
  csv: ^6.0.0              # CSV generation
  share_plus: ^7.0.0       # Android share sheet
  intl: ^0.19.0            # Date formatting

dev_dependencies:
  flutter_test: sdk
  sqflite_common_ffi: ^2.3.0  # In-memory SQLite for tests
```

## Architecture at a Glance

```
Screens → Providers (ChangeNotifier) → DAOs → DatabaseHelper (sqflite)
```

- **Models**: Plain Dart classes with `fromMap()` / `toMap()`. No code generation.
- **DAOs**: One per domain (program, gym_log, running_log). Receive `DatabaseHelper` via constructor.
- **Providers**: One per domain. Extend `ChangeNotifier`. Hold DAO reference. Expose async methods.
- **Screens**: Stateless or stateful widgets. Read providers via `context.watch` / `context.read`.
- **No BLoC, no Riverpod, no GetX.** Provider + ChangeNotifier is the ceiling.

## Key Conventions

- `final` by default, `const` constructors where possible
- snake_case for DB columns and table names
- PascalCase for Dart classes, camelCase for variables/methods
- All DB operations are `async`. Never call `database.rawQuery` synchronously
- Parameterized queries only — `db.query(table, where: 'id = ?', whereArgs: [id])`
- Foreign keys enabled: execute `PRAGMA foreign_keys = ON` on every DB open
- Numeric input fields: always validate before save (> 0, not null)
- Error display: SnackBar, never print-to-console in production code

## SQLite Schema Summary

6 tables: `programs`, `program_days`, `program_exercises`, `gym_logs`, `gym_log_entries`, `running_logs`.
Full DDL is in `PRD.md` § Data Model. Key constraints:
- `gym_logs` has UNIQUE(program_day_id, date)
- `gym_log_entries.gym_log_id` has ON DELETE CASCADE
- `program_exercises.target_reps` is TEXT (supports "10-12" ranges)

## Navigation

Bottom nav with 4 tabs: Gym | Running | History | Settings.
Sub-screens push via `Navigator.push`. No named routes needed for this scale.

## Build & Run

```bash
flutter pub get
flutter analyze          # Must pass with zero issues
flutter test             # Must pass before committing
flutter build apk        # Release build
flutter run              # Debug on connected device
```
