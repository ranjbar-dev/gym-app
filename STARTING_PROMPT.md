# Starting Prompt for Copilot CLI

## First Prompt — Project Bootstrap

Paste this as your first prompt to Copilot CLI:

```
Read AGENTS.md and PRD.md in the project root thoroughly. These are the complete
specification for GymTracker — a Flutter offline fitness tracking app.

Start with Phase 1 — Project Skeleton:

1. Run `flutter create gym_tracker --platforms android` and cd into it
2. Replace pubspec.yaml with the dependencies listed in .github/copilot-instructions.md
   (sqflite, path, provider, csv, share_plus, intl, and dev deps sqflite_common_ffi)
3. Run `flutter pub get` to verify all dependencies resolve
4. Create the full directory structure from AGENTS.md § Project Structure —
   create all directories and empty placeholder files with TODO comments
5. Set minSdkVersion to 21 in android/app/build.gradle

Do NOT implement any business logic yet. Just the skeleton — directories, empty files
with class stubs, and pubspec. After you're done, list what you created and confirm
flutter analyze passes.
```

---

## Continuation Prompts

After Phase 1 is done, use these prompts in order:

### Phase 2 — Models
```
Continue with the implementation plan from AGENTS.md. Implement Phase 2 — Models.

Create the 3 model files in lib/models/:
- program.dart (Program, ProgramDay, ProgramExercise classes)
- gym_log.dart (GymLog, GymLogEntry classes)
- running_log.dart (RunningLog class)

Each class needs: all fields from PRD.md data model, a fromMap() factory constructor,
and a toMap() method. Use the exact column names from the database schema.
Run flutter analyze when done.
```

### Phase 3 — Database Layer
```
Continue with Phase 3 — Database Layer.

Implement lib/database/database_helper.dart as a singleton that:
- Opens gym_tracker.db with PRAGMA foreign_keys = ON
- Creates all 6 tables in onCreate using the exact DDL from database.instructions.md
- Version 1

Then implement the 3 DAOs (program_dao.dart, gym_log_dao.dart, running_log_dao.dart)
with full CRUD operations. Key methods:
- ProgramDao: getActiveProgram, getDaysForProgram, getExercisesForDay, setActiveProgram
- GymLogDao: saveLog (upsert), getLastNSessionsForDay(dayId, n), getLogWithEntries
- RunningLogDao: insert, getAll, getRecent(limit)

Run flutter analyze when done.
```

### Phase 4 — DB Tests
```
Continue with Phase 4 — Database Tests.

Write unit tests for all 3 DAOs using sqflite_common_ffi with in-memory databases.
Follow the testing.instructions.md conventions. Test every public method including
edge cases: duplicate unique keys, cascade deletes, empty results, last-2-sessions
ordering. Run flutter test and fix any failures.
```

### Phase 5 — Providers
```
Continue with Phase 5 — Providers.

Create 3 providers in lib/providers/ (ProgramProvider, GymLogProvider, RunningLogProvider).
Each extends ChangeNotifier, takes its DAO in the constructor, and exposes async methods
that call the DAO and notifyListeners. Include loading and error state fields.
Run flutter analyze.
```

### Phase 6 — App Shell
```
Continue with Phase 6 — App Shell.

Implement main.dart (MultiProvider setup + runApp) and app.dart (MaterialApp with a
Scaffold containing a BottomNavigationBar with 4 tabs: Gym, Running, History, Settings).
Each tab shows a placeholder text for now. Use a clean Material 3 theme.
Run flutter run to verify it launches and tabs switch correctly.
```

### Phase 7 — Settings (Program Management)
```
Continue with Phase 7 — Settings: Program Management.

Implement the 4 settings screens from PRD.md:
- settings_screen.dart — Settings tab home with "Manage Programs" and "Export Data" options
- program_list_screen.dart — List all programs, active highlighted, create/edit/delete/activate
- program_editor_screen.dart — Edit program name, list of days, add/remove/reorder days
- day_editor_screen.dart — Edit day name/label/cardio note, manage exercises list

Wire everything through ProgramProvider. Test CRUD flow end-to-end on device.
```

### Phase 8 — Gym Tab
```
Continue with Phase 8 — Gym Tab.

Implement the 2 gym screens:
- day_selection_screen.dart — Shows active program's day cards, tap to open logging
- gym_logging_screen.dart — Date picker (default today), collapsible last-2-sessions panel
  showing previous logs for this day-type, exercise list with pre-populated set input rows
  (set number, reps input, weight_kg input), cardio note at bottom, save button with
  overwrite confirmation if log exists for same date+day

This is the most complex screen. Follow PRD.md § F2 exactly.
```

### Phase 9 — Running Tab
```
Continue with Phase 9 — Running Tab.

Implement running_screen.dart with:
- Entry form: date (default today), distance_km, duration_minutes, calories
- Save button that creates a new RunningLog entry
- Below the form: list of last 5 running entries (read-only)
Wire through RunningLogProvider.
```

### Phase 10 — History Tab
```
Continue with Phase 10 — History Tab.

Implement:
- history_list_screen.dart — Combined chronological list of gym + running sessions,
  newest first. Filter bar with date range picker and type filter (All/Gym/Running).
  Gym items show date + day label + exercise count. Running items show date + km + min + cal.
- history_detail_screen.dart — Tap a gym item → full exercise breakdown. Tap a running
  item → full details. Read-only.
```

### Phase 11 — CSV Export
```
Continue with Phase 11 — CSV Export.

Implement lib/utils/csv_exporter.dart that:
- Queries all gym logs + entries and all running logs
- Generates a single CSV with columns: date, type, day_label, exercise_name, set_number,
  reps, weight_kg, distance_km, duration_minutes, calories
- Gym rows fill exercise columns, running columns empty. Running rows vice versa.
- Sorted by date ascending.

Add an "Export All Data" button in settings_screen.dart that calls the exporter
and opens Android share sheet via share_plus.
```

### Phase 12 — Polish
```
Final phase — Polish.

1. Add input validation on all forms (no empty fields, numbers > 0)
2. Add empty state messages on all list screens
3. Add loading indicators on async operations
4. Verify SnackBar error handling works on DB failures
5. Run flutter analyze — fix all warnings
6. Run flutter test — fix all failures
7. Test the full flow on device: create program → log gym session → log run →
   view history → export CSV
```
