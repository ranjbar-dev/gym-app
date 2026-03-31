# PRD — GymTracker: Offline Fitness Logging App

## Overview

GymTracker is a minimal, fully offline Android app built with Flutter for tracking gym workouts and running sessions. All data is stored locally on the device with CSV export capability. The app is English-only and designed for a single user.

**Goal:** Provide a fast, no-frills way to log gym exercises (sets/reps/weight) against a customizable weekly program, log running sessions (distance/time/calories), and review recent performance at a glance.

---

## Target User

- Single user (personal use)
- Gym-goer following a structured weekly program (e.g., 6-day split)
- Also runs and wants to track distance/time/calories
- Wants quick data entry with easy reference to recent sessions
- No cloud sync, no social features, no account needed

---

## Non-Functional Requirements

| Requirement | Specification |
|---|---|
| Platform | Android only |
| Framework | Flutter |
| Language | English only |
| Data storage | Local SQLite (fully offline) |
| Authentication | None (single user) |
| Export | CSV via Android share sheet or Downloads |
| Min Android version | API 21 (Android 5.0) — reasonable default |
| Performance | Instant UI response, no loading spinners for local data |

---

## Navigation Structure

Bottom navigation bar with 4 tabs:

1. **Gym** — Default landing. Shows active program's weekly days as cards.
2. **Running** — Quick-entry form for running sessions.
3. **History** — Scrollable list of all past sessions (gym + running), filterable by date and type.
4. **Settings** — Program management, CSV export, app info.

No splash screen. No onboarding. App opens directly to the Gym tab.

---

## Feature Specifications

### F1: Gym Program Management (Settings Tab)

#### F1.1: Program List Screen
- Displays all created programs
- Active program is visually highlighted
- Actions per program: Edit, Delete, Set as Active
- "Create New Program" button
- Only one program can be active at a time
- Cannot delete the active program without deactivating it first

#### F1.2: Program Editor Screen
- Edit program name
- List of days with day_name + label (e.g., "Saturday — Chest + Front Shoulder")
- Add / remove / reorder days
- Day names are free-text (not locked to weekday names)
- Tap a day → opens Day Editor

#### F1.3: Day Editor Screen
- Edit day name and label
- Edit cardio note (free-text, e.g., "Elliptical 20 min moderate")
- List of exercises, each with:
  - `exercise_name` (free-text)
  - `target_sets` (integer)
  - `target_reps` (text, supports ranges like "10-12")
  - `rest_seconds` (integer)
- Add / remove / reorder exercises
- No predefined exercise database — all free-text input

#### F1.4: Program Edit Safety
- Editing a program does NOT alter existing gym logs
- Historical logs retain the exercise names and values as they were when saved

---

### F2: Gym Workout Logging (Gym Tab)

#### F2.1: Day Selection Screen (Gym Tab Home)
- Shows the active program's days as tappable cards
- Each card shows: day name, label, and a checkmark if logged today
- Rest days shown as dimmed/non-tappable cards
- If no active program, show a prompt to create one in Settings

#### F2.2: Gym Logging Screen
Opened by tapping a day card. Layout from top to bottom:

1. **Date selector** — defaults to today, editable (for backfilling missed days)
2. **Last 2 Sessions panel** — collapsible section showing the last 2 logged sessions for this same program day, displayed as compact tables:
   - Each session shows: date, and for each exercise: sets × reps, weight (kg)
   - Sorted most recent first
3. **Exercise list** — all exercises from the program day template:
   - Each exercise shows its name and target info (e.g., "4 sets × 10-12 reps, 60s rest")
   - Below each exercise: pre-populated input rows matching `target_sets` count
   - Each row: set number (auto), reps (numeric input), weight_kg (numeric input)
   - User can add extra sets beyond the target if needed
4. **Cardio reminder** — displays the day's cardio_note at the bottom (read-only)
5. **Save button**

#### F2.3: Save Behavior
- Creates a `gym_log` entry + associated `gym_log_entries`
- If a log already exists for the same date + program_day combination:
  - Show confirmation dialog: "A log already exists for [Day] on [Date]. Overwrite?"
  - On confirm: replace existing log
  - On cancel: return to editing

---

### F3: Running Logging (Running Tab)

#### F3.1: Running Entry Form
- **Date** — defaults to today, editable
- **Distance** — numeric input, km (supports decimals, e.g., 5.2)
- **Duration** — numeric input, minutes (integer)
- **Calories** — numeric input, integer (manual entry from watch/treadmill)
- **Save button**

#### F3.2: Recent Runs List
- Below the form, show the last 5 running entries
- Each entry: date, distance km, duration min, calories
- Tapping an entry does nothing (read-only, no edit in MVP)

#### F3.3: Save Behavior
- Multiple running logs per day are allowed (e.g., morning and evening run)
- No overwrite logic — each save creates a new entry

---

### F4: History (History Tab)

#### F4.1: History List
- Single chronological list (newest first) combining gym and running sessions
- Each item shows:
  - **Gym:** date, day label (e.g., "Chest + Front Shoulder"), exercise count summary
  - **Running:** date, distance km, duration min, calories
- Visual differentiation between gym and running entries (icon or color tag)

#### F4.2: Filters
- **Date range picker** — start date / end date
- **Type filter** — All / Gym / Running
- Filters are applied in combination

#### F4.3: Detail View
- Tapping a gym history item → shows full session detail (all exercises with sets/reps/weight)
- Tapping a running history item → shows full entry detail (date, distance, duration, calories)
- Read-only in MVP (no editing past logs)

---

### F5: CSV Export (Settings Tab)

#### F5.1: Export Button
- Single "Export All Data" button in Settings
- No date range selection in MVP — exports everything

#### F5.2: CSV Format
Single file with the following columns:

```
date, type, day_label, exercise_name, set_number, reps, weight_kg, distance_km, duration_minutes, calories
```

- **Gym rows:** `type` = "gym", `day_label` filled, exercise fields filled, running fields empty
- **Running rows:** `type` = "running", `day_label` empty, exercise fields empty, running fields filled
- Sorted by date ascending

#### F5.3: Share/Save
- On export, open Android's native share sheet
- User can choose to save to Downloads, send via email, etc.

---

## Data Model (SQLite)

### Table: `programs`

| Column | Type | Notes |
|---|---|---|
| id | INTEGER PK | Auto-increment |
| name | TEXT | e.g., "6-Day Fat Loss" |
| is_active | INTEGER | 0 or 1, only one row should be 1 |
| created_at | TEXT | ISO 8601 timestamp |

### Table: `program_days`

| Column | Type | Notes |
|---|---|---|
| id | INTEGER PK | Auto-increment |
| program_id | INTEGER FK | References programs.id |
| day_name | TEXT | e.g., "Saturday" |
| label | TEXT | e.g., "Chest + Front Shoulder" |
| sort_order | INTEGER | Display ordering |
| cardio_note | TEXT | Nullable, e.g., "Elliptical 20 min moderate" |

### Table: `program_exercises`

| Column | Type | Notes |
|---|---|---|
| id | INTEGER PK | Auto-increment |
| program_day_id | INTEGER FK | References program_days.id |
| exercise_name | TEXT | Free-text |
| target_sets | INTEGER | e.g., 4 |
| target_reps | TEXT | e.g., "10-12" |
| rest_seconds | INTEGER | e.g., 60 |
| sort_order | INTEGER | Display ordering |

### Table: `gym_logs`

| Column | Type | Notes |
|---|---|---|
| id | INTEGER PK | Auto-increment |
| program_day_id | INTEGER FK | References program_days.id |
| date | TEXT | ISO 8601 date (YYYY-MM-DD) |

**Unique constraint:** (program_day_id, date) — one log per day per program day.

### Table: `gym_log_entries`

| Column | Type | Notes |
|---|---|---|
| id | INTEGER PK | Auto-increment |
| gym_log_id | INTEGER FK | References gym_logs.id, CASCADE DELETE |
| exercise_name | TEXT | Stored as text, not FK (preserves history) |
| set_number | INTEGER | 1, 2, 3... |
| reps | INTEGER | Actual reps performed |
| weight_kg | REAL | Actual weight used |

### Table: `running_logs`

| Column | Type | Notes |
|---|---|---|
| id | INTEGER PK | Auto-increment |
| date | TEXT | ISO 8601 date (YYYY-MM-DD) |
| distance_km | REAL | e.g., 5.2 |
| duration_minutes | INTEGER | e.g., 32 |
| calories | INTEGER | Manual entry |

---

## Screen Inventory

| Screen | Tab | Description |
|---|---|---|
| Day Selection | Gym | Active program day cards |
| Gym Logging | Gym | Log sets/reps/weight with last 2 sessions visible |
| Running Entry | Running | Quick form + recent runs list |
| History List | History | Combined chronological list with filters |
| History Detail | History | Full session detail (gym or running) |
| Program List | Settings | Manage programs |
| Program Editor | Settings | Edit program name + days |
| Day Editor | Settings | Edit day exercises + cardio note |
| Export | Settings | CSV export button + app info |

---

## Decision Log

| # | Decision | Alternatives Considered | Rationale |
|---|---|---|---|
| 1 | Flat bottom-nav architecture (Gym/Running/History/Settings) | Session-centric architecture with open/close lifecycle | Simpler to build, matches MVP goal, no session state management overhead |
| 2 | exercise_name stored as text in gym_log_entries, not FK | FK to program_exercises | Protects historical data integrity when program is edited or deleted |
| 3 | target_reps as text field | Integer field | Supports range notation like "10-12" as used in real training programs |
| 4 | Single CSV export combining gym + running rows | Separate files per activity type | User preference — simpler UX with one export action |
| 5 | No predefined exercise database | Searchable exercise DB with categories | YAGNI — free-text input is sufficient for single user, avoids maintenance burden |
| 6 | Manual calorie entry for running | Auto-calculation from weight/distance/time | User preference — calorie data comes from external device (watch/treadmill) |
| 7 | Last 2 sessions shown per program day-type | Per-exercise history comparison | User preference — less UI clutter, provides session-level context |
| 8 | Overwrite gym log on same date+day with confirmation | Allow multiple logs per day per program-day | Prevents duplicate entries, keeps data clean and unambiguous |
| 9 | No profile or body stats tracking | Profile with weight log over time | User preference — keep the app minimal and focused |
| 10 | SQLite via local Flutter package | Hive (NoSQL), SharedPreferences | Relational data model maps naturally to SQL, mature Flutter ecosystem (sqflite/drift) |

---

## Assumptions

- SQLite via a Flutter package (sqflite or drift) for local storage
- No authentication — single user, no login
- CSV export uses Android's native share sheet (via `share_plus` or similar Flutter package)
- Cardio notes in gym program are informational text only — no live rest timer or countdown in MVP
- Cardio entries within gym days (e.g., "Elliptical 20 min") are part of the gym session's cardio_note, not logged as separate running entries
- Running logs are a separate activity type from gym sessions
- No editing of past logs in MVP — history is read-only
- App targets Android API 21+ (Android 5.0)

---

## Out of Scope (MVP)

- iOS support
- Cloud sync / backup
- Rest timer / countdown between sets
- Charts or progress graphs
- Exercise database with categories/muscle groups
- Body weight or measurement tracking
- Editing past logs from history
- Date range selection for CSV export
- Multi-language support
- Notifications or reminders
- Import program from file/PDF
