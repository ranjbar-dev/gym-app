# AGENTS.md — GymTracker Flutter App

## Project Identity

GymTracker is a minimal, fully offline Android fitness tracking app built with Flutter.
It tracks gym workouts (sets/reps/weight against a customizable weekly program) and
running sessions (distance/time/calories). All data is stored locally in SQLite.
English only. Single user. No cloud sync, no authentication.

## Source of Truth

- `PRD.md` — Complete product requirements, data model, screen inventory, and decision log.
  **Read this file before starting any feature work.** Every screen, table, and workflow
  is defined there. Do not invent features or tables not in the PRD.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x (Dart) |
| Platform | Android only (minSdk 21) |
| Local DB | SQLite via `sqflite` package |
| State management | `provider` (keep it simple, no BLoC/Riverpod unless justified) |
| Navigation | Bottom nav (4 tabs) + Navigator push for sub-screens |
| CSV export | `csv` package + `share_plus` for Android share sheet |
| Testing | `flutter_test` + `sqflite_common_ffi` for DB tests |

## Project Structure

```
gym_tracker/
├── AGENTS.md
├── PRD.md
├── .github/
│   ├── copilot-instructions.md
│   └── instructions/
│       ├── dart-flutter.instructions.md
│       ├── database.instructions.md
│       └── testing.instructions.md
├── lib/
│   ├── main.dart
│   ├── app.dart                         # MaterialApp, bottom nav, theme
│   ├── models/                          # Data classes (plain Dart)
│   │   ├── program.dart                 # Program, ProgramDay, ProgramExercise
│   │   ├── gym_log.dart                 # GymLog, GymLogEntry
│   │   └── running_log.dart             # RunningLog
│   ├── database/                        # SQLite layer
│   │   ├── database_helper.dart         # Singleton, open/create/migrate DB
│   │   ├── program_dao.dart             # CRUD for programs, days, exercises
│   │   ├── gym_log_dao.dart             # CRUD for gym logs + entries
│   │   └── running_log_dao.dart         # CRUD for running logs
│   ├── providers/                       # State management (ChangeNotifier)
│   │   ├── program_provider.dart
│   │   ├── gym_log_provider.dart
│   │   └── running_log_provider.dart
│   ├── screens/                         # Full-page screens
│   │   ├── gym/
│   │   │   ├── day_selection_screen.dart
│   │   │   └── gym_logging_screen.dart
│   │   ├── running/
│   │   │   └── running_screen.dart
│   │   ├── history/
│   │   │   ├── history_list_screen.dart
│   │   │   └── history_detail_screen.dart
│   │   └── settings/
│   │       ├── settings_screen.dart
│   │       ├── program_list_screen.dart
│   │       ├── program_editor_screen.dart
│   │       └── day_editor_screen.dart
│   ├── widgets/                         # Reusable UI components
│   │   ├── exercise_input_row.dart
│   │   ├── session_summary_card.dart
│   │   └── filter_bar.dart
│   └── utils/
│       ├── csv_exporter.dart
│       └── date_utils.dart
├── test/
│   ├── database/
│   ├── models/
│   └── providers/
├── pubspec.yaml
└── android/
```

## Behavioral Rules

### Planning
- Before implementing any feature, read `PRD.md` to understand the full scope.
- Implement features in the order listed in the implementation plan below.
- One feature at a time. Finish and test before moving to the next.

### Coding
- Write idiomatic Dart. Use `final` by default. Prefer `const` constructors.
- All model classes are plain Dart with `fromMap` / `toMap` factory methods for SQLite.
- DAOs are plain classes with a `DatabaseHelper` dependency (constructor injection).
- Providers extend `ChangeNotifier` and hold the DAO as a dependency.
- No global variables. No singletons except `DatabaseHelper`.
- Keep widgets small. Extract sub-widgets when a build method exceeds 80 lines.
- Use `async`/`await` for all DB operations. Never block the UI thread.

### Database
- All schema changes go through `DatabaseHelper.onCreate` or `onUpgrade` with versioning.
- Table and column names use `snake_case`.
- Always use parameterized queries — never concatenate SQL strings.
- Foreign key constraints must be enabled (`PRAGMA foreign_keys = ON`).
- CASCADE DELETE on `gym_log_entries.gym_log_id`.

### Testing
- Write unit tests for every DAO method using `sqflite_common_ffi` (in-memory DB).
- Write unit tests for model `fromMap` / `toMap` round-trips.
- Write widget tests for form validation on logging screens.

### Error Handling
- Wrap all DB operations in try-catch. Surface errors via SnackBar, never crash silently.
- Validate all numeric inputs (reps, weight, distance, duration, calories) before saving.

### Git
- One commit per logical unit of work.
- Commit messages: `feat: ...`, `fix: ...`, `refactor: ...`, `test: ...`
- Run `flutter analyze` and `flutter test` before every commit. Fix all warnings.

## Implementation Order

Follow this sequence strictly:

1. **Project skeleton** — `flutter create`, pubspec dependencies, directory structure
2. **Models** — `program.dart`, `gym_log.dart`, `running_log.dart` with fromMap/toMap
3. **Database layer** — `DatabaseHelper` + all 3 DAOs with full CRUD
4. **Unit tests for DB** — Test every DAO method
5. **Providers** — Wire DAOs into ChangeNotifier providers
6. **App shell** — `main.dart`, `app.dart` with bottom nav (4 empty tabs)
7. **Settings: Program management** — Program list, editor, day editor screens
8. **Gym tab** — Day selection + gym logging screen with last-2-sessions panel
9. **Running tab** — Entry form + recent runs list
10. **History tab** — Combined list with filters + detail view
11. **CSV export** — Exporter utility + share integration in Settings
12. **Polish** — Input validation, error handling, empty states, visual cleanup
