---
applyTo: "lib/**/*.dart"
---

# Dart / Flutter Conventions

## Dart Style
- Use `final` for all local variables unless reassignment is needed
- Prefer `const` constructors for widgets with no mutable state
- Use trailing commas for multi-line argument lists (enables better formatting)
- Keep methods under 30 lines. Extract helper methods or sub-widgets when longer
- Use `late final` only when lazy initialization is genuinely needed, not as a workaround

## Widget Rules
- Prefer `StatelessWidget` unless local mutable state is required
- If a `build()` method exceeds 80 lines, extract child widgets into separate widget classes
- Access providers with `context.watch<T>()` for rebuilds, `context.read<T>()` for one-time access
- Show loading state while async data is being fetched (CircularProgressIndicator)
- Show empty state messages when lists have no data (never show a blank screen)

## Model Classes (lib/models/)
- Plain Dart classes, no code generation, no freezed, no json_serializable
- Every model has: `fromMap(Map<String, dynamic>)` factory constructor and `Map<String, dynamic> toMap()` method
- Use `int` for IDs, `double` for weight_kg/distance_km, `String` for dates (ISO 8601)
- `target_reps` is always `String` (supports "10-12" ranges)

## DAO Classes (lib/database/)
- Constructor takes `DatabaseHelper` instance
- All public methods are `Future<T>` — no synchronous DB access
- Use `db.insert`, `db.query`, `db.update`, `db.delete` helpers — not raw SQL unless necessary
- Always use parameterized queries with `whereArgs`
- Return typed model objects, not raw `Map<String, dynamic>`

## Providers (lib/providers/)
- Extend `ChangeNotifier`
- Constructor takes the relevant DAO
- Call `notifyListeners()` after every state mutation
- Keep business logic in providers, not in widgets
- Expose loading/error state for UI to react to

## Screens (lib/screens/)
- One screen per file
- Screen file name matches class name: `gym_logging_screen.dart` → `GymLoggingScreen`
- Use `Scaffold` with `AppBar` for all sub-screens
- Form validation: validate on save button press, show inline error text on fields
- Date fields default to today, allow user to change

## Error Handling
- Wrap all provider async methods in try-catch
- On error: set error state in provider, show SnackBar in UI
- Never silently swallow exceptions
- Never use `print()` for errors — use debugPrint in debug, SnackBar for user
