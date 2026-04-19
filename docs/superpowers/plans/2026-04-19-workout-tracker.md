# Workout Tracker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a lightweight Android Flutter app for tracking pushup and pullup progressions, fully local, with a unified home screen, guided-but-flexible session flow, and simple JSON persistence.

**Architecture:** Three layers — (1) constant schedule data, (2) Riverpod state + single-file JSON persistence, (3) four Flutter screens (Home, Session, Settings, History). In-progress session ticks are in-memory only; only `Finish session` commits to disk.

**Tech Stack:** Flutter (stable), Dart, flutter_riverpod ^2.5, path_provider ^2.1, intl ^0.19. Material 3, system theme. No SQL, no codegen, no backend.

**Spec reference:** `docs/superpowers/specs/2026-04-19-workout-tracker-design.md`

**VCS:** Use `jj commit -m "..."` after each task per project convention.

**Running the app:** Flutter commands that launch an emulator / device (e.g. `flutter run`) MUST be executed by the user outside the sandbox. Agent-run commands are limited to `flutter pub get`, `flutter analyze`, and `flutter test`.

---

## File Structure

```
pubspec.yaml
lib/
  main.dart                            # MaterialApp, ProviderScope, theme, routing
  models/
    schedule.dart                      # ScheduleSession, SetSpec
    app_state.dart                     # MethodState, LoggedSession, LoggedSet, AppState + JSON
  data/
    pushups_schedule.dart              # const List<List<ScheduleSession>> (by column)
    pullups_schedule.dart              # const List<List<ScheduleSession>> (by column)
    schedule_lookup.dart               # columnFor(testMax, method); sessionAt(method, state)
  state/
    persistence.dart                   # load/save app_state.json atomically
    app_state_notifier.dart            # AppStateNotifier extends StateNotifier<AppState>
    providers.dart                     # riverpod providers (AppState, derived values)
  ui/
    home_screen.dart
    session_screen.dart
    settings_screen.dart
    history_screen.dart
    widgets/
      method_card.dart
      rest_progress_bar.dart
      actual_reps_dialog.dart
test/
  models/
    app_state_test.dart
  data/
    schedule_lookup_test.dart
  state/
    persistence_test.dart
    app_state_notifier_test.dart
  widget/
    setup_flow_test.dart
    session_flow_test.dart
```

Each file has one responsibility. Models are pure data. `data/` holds the constant schedule table + lookup. `state/` holds persistence and the Riverpod notifier. `ui/` is widgets only — no business logic.

---

## Task 1: Scaffold Flutter project

**Files:**
- Create: `pubspec.yaml`
- Create: various Flutter boilerplate via `flutter create`

- [ ] **Step 1: Initialize Flutter project (Android-only)**

Run:
```bash
flutter create --org ai.techwolf --platforms=android --project-name workout_tracker .
```

This generates `pubspec.yaml`, `android/`, `lib/main.dart` with a counter demo, `test/widget_test.dart`.

- [ ] **Step 2: Replace dependencies in `pubspec.yaml`**

Open `pubspec.yaml`. Replace the `dependencies:` block (keep `flutter:` and `cupertino_icons` entries) with:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.1
  path_provider: ^2.1.3
  intl: ^0.19.0
  cupertino_icons: ^1.0.8
```

Leave `dev_dependencies` as default (`flutter_test`, `flutter_lints`).

- [ ] **Step 3: Install dependencies**

Run: `flutter pub get`
Expected: succeeds, writes `pubspec.lock`.

- [ ] **Step 4: Delete the generated demo and replace with a minimal entry**

Overwrite `lib/main.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: WorkoutTrackerApp()));
}

class WorkoutTrackerApp extends StatelessWidget {
  const WorkoutTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Tracker',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true, brightness: Brightness.dark),
      home: const Scaffold(body: Center(child: Text('Workout Tracker'))),
    );
  }
}
```

Delete `test/widget_test.dart` (it tests the deleted counter demo).

- [ ] **Step 5: Verify the project analyzes cleanly**

Run: `flutter analyze`
Expected: `No issues found!`

- [ ] **Step 6: Commit**

```bash
jj commit -m "Scaffold Flutter Android project with Riverpod"
```

---

## Task 2: Schedule data model

**Files:**
- Create: `lib/models/schedule.dart`
- Create: `test/models/schedule_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/models/schedule_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/schedule.dart';

void main() {
  test('ScheduleSession totalTargetReps sums set targets', () {
    const session = ScheduleSession(
      week: 2,
      day: 1,
      sets: [
        SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
        SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 60),
        SetSpec(targetReps: 5, isMaxOut: true, restSeconds: 60),
      ],
    );
    expect(session.totalTargetReps, 19);
    expect(session.label, 'Week 2 · Day 1');
  });
}
```

- [ ] **Step 2: Run the test — expect failure (import not found)**

Run: `flutter test test/models/schedule_test.dart`
Expected: FAIL with "Target of URI doesn't exist" for `lib/models/schedule.dart`.

- [ ] **Step 3: Implement the model**

Create `lib/models/schedule.dart`:
```dart
class SetSpec {
  final int targetReps;
  final bool isMaxOut;
  final int restSeconds;

  const SetSpec({
    required this.targetReps,
    required this.isMaxOut,
    required this.restSeconds,
  });
}

class ScheduleSession {
  final int week;
  final int day;
  final List<SetSpec> sets;

  const ScheduleSession({
    required this.week,
    required this.day,
    required this.sets,
  });

  int get totalTargetReps =>
      sets.fold(0, (sum, s) => sum + s.targetReps);

  String get label => 'Week $week · Day $day';
}
```

- [ ] **Step 4: Run the test — expect pass**

Run: `flutter test test/models/schedule_test.dart`
Expected: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
jj commit -m "Add ScheduleSession and SetSpec models"
```

---

## Task 3: App state models with JSON serialization

**Files:**
- Create: `lib/models/app_state.dart`
- Create: `test/models/app_state_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/models/app_state_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';

void main() {
  test('AppState round-trips through JSON', () {
    final original = AppState(
      version: 1,
      pushups: MethodState(initialTestMax: 12, currentSessionIndex: 3),
      pullups: MethodState(initialTestMax: null, currentSessionIndex: -1),
      history: [
        LoggedSession(
          method: 'pushups',
          scheduleIndex: 2,
          startedAt: DateTime.utc(2026, 4, 17, 7, 0),
          completedAt: DateTime.utc(2026, 4, 17, 7, 12),
          sets: const [
            LoggedSet(targetReps: 6, actualReps: 6),
            LoggedSet(targetReps: 6, actualReps: 5),
          ],
        ),
      ],
    );

    final roundTripped = AppState.fromJson(original.toJson());

    expect(roundTripped.pushups.initialTestMax, 12);
    expect(roundTripped.pushups.currentSessionIndex, 3);
    expect(roundTripped.pullups.initialTestMax, isNull);
    expect(roundTripped.history, hasLength(1));
    expect(roundTripped.history.first.sets[1].actualReps, 5);
    expect(roundTripped.history.first.completedAt.toIso8601String(),
        original.history.first.completedAt.toIso8601String());
  });

  test('AppState.empty has null maxes and -1 indexes', () {
    final s = AppState.empty();
    expect(s.pushups.initialTestMax, isNull);
    expect(s.pushups.currentSessionIndex, -1);
    expect(s.pullups.initialTestMax, isNull);
    expect(s.history, isEmpty);
  });
}
```

- [ ] **Step 2: Run the test — expect failure**

Run: `flutter test test/models/app_state_test.dart`
Expected: FAIL (import not found).

- [ ] **Step 3: Implement the models**

Create `lib/models/app_state.dart`:
```dart
class MethodState {
  final int? initialTestMax;
  final int currentSessionIndex;
  final DateTime? completedAt;

  const MethodState({
    required this.initialTestMax,
    required this.currentSessionIndex,
    this.completedAt,
  });

  MethodState copyWith({
    Object? initialTestMax = _sentinel,
    int? currentSessionIndex,
    Object? completedAt = _sentinel,
  }) =>
      MethodState(
        initialTestMax: initialTestMax == _sentinel
            ? this.initialTestMax
            : initialTestMax as int?,
        currentSessionIndex: currentSessionIndex ?? this.currentSessionIndex,
        completedAt: completedAt == _sentinel
            ? this.completedAt
            : completedAt as DateTime?,
      );

  Map<String, dynamic> toJson() => {
        'initialTestMax': initialTestMax,
        'currentSessionIndex': currentSessionIndex,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory MethodState.fromJson(Map<String, dynamic> json) => MethodState(
        initialTestMax: json['initialTestMax'] as int?,
        currentSessionIndex: json['currentSessionIndex'] as int,
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.parse(json['completedAt'] as String),
      );
}

class LoggedSet {
  final int targetReps;
  final int actualReps;

  const LoggedSet({required this.targetReps, required this.actualReps});

  Map<String, dynamic> toJson() => {
        'targetReps': targetReps,
        'actualReps': actualReps,
      };

  factory LoggedSet.fromJson(Map<String, dynamic> json) => LoggedSet(
        targetReps: json['targetReps'] as int,
        actualReps: json['actualReps'] as int,
      );
}

class LoggedSession {
  final String method;
  final int scheduleIndex;
  final DateTime startedAt;
  final DateTime completedAt;
  final List<LoggedSet> sets;

  const LoggedSession({
    required this.method,
    required this.scheduleIndex,
    required this.startedAt,
    required this.completedAt,
    required this.sets,
  });

  int get totalActualReps =>
      sets.fold(0, (sum, s) => sum + s.actualReps);

  Map<String, dynamic> toJson() => {
        'method': method,
        'scheduleIndex': scheduleIndex,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt.toIso8601String(),
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  factory LoggedSession.fromJson(Map<String, dynamic> json) => LoggedSession(
        method: json['method'] as String,
        scheduleIndex: json['scheduleIndex'] as int,
        startedAt: DateTime.parse(json['startedAt'] as String),
        completedAt: DateTime.parse(json['completedAt'] as String),
        sets: (json['sets'] as List<dynamic>)
            .map((e) => LoggedSet.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class AppState {
  final int version;
  final MethodState pushups;
  final MethodState pullups;
  final List<LoggedSession> history;

  const AppState({
    required this.version,
    required this.pushups,
    required this.pullups,
    required this.history,
  });

  factory AppState.empty() => const AppState(
        version: 1,
        pushups: MethodState(initialTestMax: null, currentSessionIndex: -1),
        pullups: MethodState(initialTestMax: null, currentSessionIndex: -1),
        history: [],
      );

  AppState copyWith({
    MethodState? pushups,
    MethodState? pullups,
    List<LoggedSession>? history,
  }) =>
      AppState(
        version: version,
        pushups: pushups ?? this.pushups,
        pullups: pullups ?? this.pullups,
        history: history ?? this.history,
      );

  Map<String, dynamic> toJson() => {
        'version': version,
        'pushups': pushups.toJson(),
        'pullups': pullups.toJson(),
        'history': history.map((s) => s.toJson()).toList(),
      };

  factory AppState.fromJson(Map<String, dynamic> json) => AppState(
        version: json['version'] as int? ?? 1,
        pushups: MethodState.fromJson(json['pushups'] as Map<String, dynamic>),
        pullups: MethodState.fromJson(json['pullups'] as Map<String, dynamic>),
        history: (json['history'] as List<dynamic>)
            .map((e) => LoggedSession.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

const Object _sentinel = Object();
```

- [ ] **Step 4: Run all tests**

Run: `flutter test`
Expected: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
jj commit -m "Add AppState models with JSON round-trip"
```

---

## Task 4: Schedule lookup

**Files:**
- Create: `lib/data/schedule_lookup.dart`
- Create: `test/data/schedule_lookup_test.dart`

`columnFor` picks a column index given the user's initial max. `sessionAt` picks a schedule session for a given method + current index. Both are pure functions taking the schedule table as input, so they can be tested without the actual pushups/pullups constants.

- [ ] **Step 1: Write the failing test**

Create `test/data/schedule_lookup_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/schedule.dart';

void main() {
  const boundaries = [6, 11, 21]; // <6 → col 0, 6-10 → col 1, 11-20 → col 2, 21+ → col 3

  group('columnFor', () {
    test('maps test max to the correct column', () {
      expect(columnFor(3, boundaries), 0);
      expect(columnFor(5, boundaries), 0);
      expect(columnFor(6, boundaries), 1);
      expect(columnFor(10, boundaries), 1);
      expect(columnFor(11, boundaries), 2);
      expect(columnFor(20, boundaries), 2);
      expect(columnFor(21, boundaries), 3);
      expect(columnFor(99, boundaries), 3);
    });
  });

  group('sessionAt', () {
    final table = <List<ScheduleSession>>[
      [
        const ScheduleSession(week: 1, day: 1, sets: [
          SetSpec(targetReps: 2, isMaxOut: false, restSeconds: 60),
        ]),
        const ScheduleSession(week: 1, day: 2, sets: [
          SetSpec(targetReps: 3, isMaxOut: true, restSeconds: 60),
        ]),
      ],
      [
        const ScheduleSession(week: 1, day: 1, sets: [
          SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
        ]),
        const ScheduleSession(week: 1, day: 2, sets: [
          SetSpec(targetReps: 7, isMaxOut: true, restSeconds: 60),
        ]),
      ],
    ];

    test('returns the session at [column][index]', () {
      final s = sessionAt(table: table, column: 1, index: 0);
      expect(s.sets.first.targetReps, 6);
    });

    test('scheduleLength returns the column length', () {
      expect(scheduleLength(table: table, column: 0), 2);
    });

    test('isComplete is true when index reaches length', () {
      expect(isComplete(table: table, column: 0, index: 2), isTrue);
      expect(isComplete(table: table, column: 0, index: 1), isFalse);
    });
  });
}
```

- [ ] **Step 2: Run the test — expect failure**

Run: `flutter test test/data/schedule_lookup_test.dart`
Expected: FAIL (import not found).

- [ ] **Step 3: Implement**

Create `lib/data/schedule_lookup.dart`:
```dart
import 'package:workout_tracker/models/schedule.dart';

int columnFor(int testMax, List<int> boundaries) {
  for (var i = 0; i < boundaries.length; i++) {
    if (testMax < boundaries[i]) return i;
  }
  return boundaries.length;
}

ScheduleSession sessionAt({
  required List<List<ScheduleSession>> table,
  required int column,
  required int index,
}) =>
    table[column][index];

int scheduleLength({
  required List<List<ScheduleSession>> table,
  required int column,
}) =>
    table[column].length;

bool isComplete({
  required List<List<ScheduleSession>> table,
  required int column,
  required int index,
}) =>
    index >= scheduleLength(table: table, column: column);
```

- [ ] **Step 4: Run the tests**

Run: `flutter test`
Expected: All pass.

- [ ] **Step 5: Commit**

```bash
jj commit -m "Add schedule lookup helpers"
```

---

## Task 5: Pushups schedule data

**Files:**
- Create: `lib/data/pushups_schedule.dart`

The schedule table is hand-transcribed from `hundredpushups.com`. Four columns, indexed by initial test max: `<6`, `6-10`, `11-20`, `21+`. Each column has 18 sessions (6 weeks × 3 days). Last set of every session is the max-out set. Rest 60s between sets.

> **Note during implementation:** open `https://hundredpushups.com/week1.html` through `week6.html` and verify the rep counts below against the live program. Adjust if the site has changed. The structure stays the same either way.

- [ ] **Step 1: Create the schedule file**

Create `lib/data/pushups_schedule.dart`:
```dart
import 'package:workout_tracker/models/schedule.dart';

const pushupsBoundaries = [6, 11, 21];

SetSpec _set(int reps, {bool maxOut = false, int rest = 60}) =>
    SetSpec(targetReps: reps, isMaxOut: maxOut, restSeconds: rest);

ScheduleSession _session(int week, int day, List<int> reps) {
  final sets = <SetSpec>[];
  for (var i = 0; i < reps.length; i++) {
    sets.add(_set(reps[i], maxOut: i == reps.length - 1));
  }
  return ScheduleSession(week: week, day: day, sets: sets);
}

final List<List<ScheduleSession>> pushupsSchedule = [
  // Column 0: initial test < 6
  [
    _session(1, 1, [2, 3, 2, 2, 3]),
    _session(1, 2, [3, 4, 2, 3, 4]),
    _session(1, 3, [4, 5, 4, 4, 5]),
    _session(2, 1, [4, 6, 4, 4, 6]),
    _session(2, 2, [5, 6, 4, 4, 7]),
    _session(2, 3, [5, 7, 5, 5, 8]),
    _session(3, 1, [10, 12, 8, 8, 12]),
    _session(3, 2, [10, 12, 8, 8, 15]),
    _session(3, 3, [11, 13, 9, 9, 15]),
    _session(4, 1, [12, 14, 11, 10, 16]),
    _session(4, 2, [14, 16, 12, 12, 18]),
    _session(4, 3, [16, 18, 13, 13, 20]),
    _session(5, 1, [17, 19, 15, 15, 20]),
    _session(5, 2, [10, 10, 13, 13, 10, 10, 25]),
    _session(5, 3, [13, 13, 15, 15, 12, 12, 30]),
    _session(6, 1, [14, 14, 16, 14, 14, 12, 30]),
    _session(6, 2, [20, 25, 20, 15, 32]),
    _session(6, 3, [22, 30, 20, 20, 40]),
  ],
  // Column 1: 6-10
  [
    _session(1, 1, [6, 8, 6, 6, 7]),
    _session(1, 2, [6, 8, 6, 8, 7]),
    _session(1, 3, [8, 10, 7, 7, 10]),
    _session(2, 1, [9, 11, 8, 8, 11]),
    _session(2, 2, [10, 12, 9, 9, 13]),
    _session(2, 3, [12, 13, 10, 10, 15]),
    _session(3, 1, [14, 14, 10, 10, 15]),
    _session(3, 2, [14, 16, 12, 12, 17]),
    _session(3, 3, [16, 17, 14, 14, 20]),
    _session(4, 1, [18, 20, 15, 15, 20]),
    _session(4, 2, [20, 25, 15, 15, 25]),
    _session(4, 3, [22, 30, 20, 20, 28]),
    _session(5, 1, [10, 12, 8, 8, 12, 10, 30]),
    _session(5, 2, [12, 12, 10, 10, 14, 14, 35]),
    _session(5, 3, [13, 13, 15, 15, 12, 12, 40]),
    _session(6, 1, [14, 14, 18, 18, 16, 14, 45]),
    _session(6, 2, [20, 20, 18, 18, 20, 20, 50]),
    _session(6, 3, [23, 25, 22, 22, 28, 22, 55]),
  ],
  // Column 2: 11-20
  [
    _session(1, 1, [10, 12, 7, 7, 9]),
    _session(1, 2, [10, 12, 8, 8, 12]),
    _session(1, 3, [11, 15, 9, 9, 13]),
    _session(2, 1, [14, 14, 10, 10, 15]),
    _session(2, 2, [14, 16, 12, 12, 17]),
    _session(2, 3, [16, 17, 14, 14, 20]),
    _session(3, 1, [12, 17, 13, 13, 17]),
    _session(3, 2, [14, 19, 14, 14, 19]),
    _session(3, 3, [16, 21, 15, 15, 22]),
    _session(4, 1, [21, 25, 21, 21, 32]),
    _session(4, 2, [25, 29, 25, 25, 36]),
    _session(4, 3, [29, 33, 29, 29, 40]),
    _session(5, 1, [36, 40, 30, 24, 40]),
    _session(5, 2, [14, 18, 20, 16, 14, 14, 45]),
    _session(5, 3, [20, 20, 23, 22, 21, 20, 50]),
    _session(6, 1, [27, 20, 25, 25, 55]),
    _session(6, 2, [30, 22, 25, 22, 22, 24, 22, 60]),
    _session(6, 3, [30, 30, 25, 25, 30, 30, 70]),
  ],
  // Column 3: 21+
  [
    _session(1, 1, [12, 17, 13, 13, 17]),
    _session(1, 2, [14, 19, 14, 14, 19]),
    _session(1, 3, [16, 21, 15, 15, 21]),
    _session(2, 1, [17, 19, 15, 15, 20]),
    _session(2, 2, [10, 10, 13, 13, 10, 10, 25]),
    _session(2, 3, [13, 13, 15, 15, 12, 12, 30]),
    _session(3, 1, [18, 22, 16, 16, 25]),
    _session(3, 2, [20, 25, 18, 18, 28]),
    _session(3, 3, [23, 28, 20, 20, 33]),
    _session(4, 1, [21, 25, 21, 21, 32]),
    _session(4, 2, [25, 29, 25, 25, 36]),
    _session(4, 3, [29, 33, 29, 29, 40]),
    _session(5, 1, [36, 40, 30, 24, 40]),
    _session(5, 2, [14, 18, 20, 16, 14, 14, 45]),
    _session(5, 3, [20, 20, 23, 22, 21, 20, 50]),
    _session(6, 1, [30, 35, 25, 25, 50]),
    _session(6, 2, [33, 38, 27, 27, 55]),
    _session(6, 3, [35, 40, 30, 30, 60]),
  ],
];
```

- [ ] **Step 2: Verify the file analyzes**

Run: `flutter analyze lib/data/pushups_schedule.dart`
Expected: `No issues found!`

- [ ] **Step 3: Commit**

```bash
jj commit -m "Add pushups schedule table (4 columns × 18 sessions)"
```

---

## Task 6: Pullups schedule data

**Files:**
- Create: `lib/data/pullups_schedule.dart`

Same structure as pushups, transcribed from `50pullups.com`. Four columns by initial max: `<3`, `3-4`, `5-7`, `8+`. Rest 90s between sets (heavier movement).

> **Note during implementation:** open `https://www.50pullups.com/` and walk each week's page; verify rep counts below match. Adjust if the live program differs.

- [ ] **Step 1: Create the schedule file**

Create `lib/data/pullups_schedule.dart`:
```dart
import 'package:workout_tracker/models/schedule.dart';

const pullupsBoundaries = [3, 5, 8];

SetSpec _set(int reps, {bool maxOut = false, int rest = 90}) =>
    SetSpec(targetReps: reps, isMaxOut: maxOut, restSeconds: rest);

ScheduleSession _session(int week, int day, List<int> reps) {
  final sets = <SetSpec>[];
  for (var i = 0; i < reps.length; i++) {
    sets.add(_set(reps[i], maxOut: i == reps.length - 1));
  }
  return ScheduleSession(week: week, day: day, sets: sets);
}

final List<List<ScheduleSession>> pullupsSchedule = [
  // Column 0: initial test < 3
  [
    _session(1, 1, [1, 1, 1, 1, 2]),
    _session(1, 2, [1, 2, 1, 1, 2]),
    _session(1, 3, [2, 2, 1, 1, 3]),
    _session(2, 1, [2, 3, 2, 2, 3]),
    _session(2, 2, [2, 3, 2, 2, 4]),
    _session(2, 3, [3, 4, 2, 2, 4]),
    _session(3, 1, [3, 4, 3, 3, 4]),
    _session(3, 2, [4, 5, 3, 3, 5]),
    _session(3, 3, [4, 5, 4, 4, 6]),
    _session(4, 1, [5, 5, 4, 4, 6]),
    _session(4, 2, [5, 6, 4, 4, 7]),
    _session(4, 3, [6, 7, 5, 5, 8]),
    _session(5, 1, [6, 7, 5, 5, 9]),
    _session(5, 2, [7, 8, 6, 6, 10]),
    _session(5, 3, [8, 9, 6, 6, 11]),
    _session(6, 1, [8, 10, 7, 7, 12]),
    _session(6, 2, [9, 10, 7, 7, 13]),
    _session(6, 3, [10, 11, 8, 8, 14]),
  ],
  // Column 1: 3-4
  [
    _session(1, 1, [2, 3, 2, 2, 3]),
    _session(1, 2, [3, 4, 2, 2, 3]),
    _session(1, 3, [3, 4, 3, 3, 4]),
    _session(2, 1, [4, 5, 3, 3, 5]),
    _session(2, 2, [4, 5, 4, 4, 6]),
    _session(2, 3, [5, 6, 4, 4, 7]),
    _session(3, 1, [5, 6, 5, 5, 7]),
    _session(3, 2, [6, 7, 5, 5, 8]),
    _session(3, 3, [6, 8, 6, 6, 9]),
    _session(4, 1, [7, 9, 6, 6, 10]),
    _session(4, 2, [8, 10, 7, 7, 11]),
    _session(4, 3, [9, 11, 7, 7, 13]),
    _session(5, 1, [9, 11, 8, 8, 13]),
    _session(5, 2, [10, 12, 8, 8, 14]),
    _session(5, 3, [11, 13, 9, 9, 15]),
    _session(6, 1, [12, 14, 10, 10, 16]),
    _session(6, 2, [13, 15, 10, 10, 17]),
    _session(6, 3, [14, 16, 11, 11, 18]),
  ],
  // Column 2: 5-7
  [
    _session(1, 1, [4, 5, 3, 3, 5]),
    _session(1, 2, [5, 6, 4, 4, 6]),
    _session(1, 3, [5, 6, 4, 4, 7]),
    _session(2, 1, [6, 7, 5, 5, 8]),
    _session(2, 2, [6, 8, 5, 5, 9]),
    _session(2, 3, [7, 9, 6, 6, 10]),
    _session(3, 1, [8, 10, 7, 7, 10]),
    _session(3, 2, [9, 11, 7, 7, 11]),
    _session(3, 3, [10, 12, 8, 8, 13]),
    _session(4, 1, [10, 12, 9, 9, 14]),
    _session(4, 2, [11, 13, 9, 9, 15]),
    _session(4, 3, [12, 14, 10, 10, 16]),
    _session(5, 1, [13, 15, 10, 10, 17]),
    _session(5, 2, [14, 16, 11, 11, 19]),
    _session(5, 3, [15, 17, 12, 12, 20]),
    _session(6, 1, [16, 18, 12, 12, 22]),
    _session(6, 2, [17, 19, 13, 13, 24]),
    _session(6, 3, [18, 21, 14, 14, 26]),
  ],
  // Column 3: 8+
  [
    _session(1, 1, [6, 7, 5, 5, 7]),
    _session(1, 2, [7, 8, 5, 5, 8]),
    _session(1, 3, [7, 9, 6, 6, 10]),
    _session(2, 1, [8, 10, 7, 7, 11]),
    _session(2, 2, [9, 11, 7, 7, 12]),
    _session(2, 3, [10, 12, 8, 8, 13]),
    _session(3, 1, [10, 12, 9, 9, 14]),
    _session(3, 2, [11, 13, 9, 9, 15]),
    _session(3, 3, [12, 14, 10, 10, 17]),
    _session(4, 1, [13, 15, 10, 10, 18]),
    _session(4, 2, [14, 16, 11, 11, 20]),
    _session(4, 3, [15, 18, 12, 12, 22]),
    _session(5, 1, [16, 19, 12, 12, 24]),
    _session(5, 2, [17, 20, 13, 13, 26]),
    _session(5, 3, [18, 22, 14, 14, 28]),
    _session(6, 1, [20, 24, 15, 15, 30]),
    _session(6, 2, [21, 25, 16, 16, 33]),
    _session(6, 3, [22, 26, 17, 17, 36]),
  ],
];
```

- [ ] **Step 2: Verify the file analyzes**

Run: `flutter analyze lib/data/pullups_schedule.dart`
Expected: `No issues found!`

- [ ] **Step 3: Commit**

```bash
jj commit -m "Add pullups schedule table (4 columns × 18 sessions)"
```

---

## Task 7: Persistence layer

**Files:**
- Create: `lib/state/persistence.dart`
- Create: `test/state/persistence_test.dart`

Persistence uses `path_provider` in production. For testability, the function accepts an optional directory override. Writes are atomic (write to temp, rename).

- [ ] **Step 1: Write the failing test**

Create `test/state/persistence_test.dart`:
```dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/persistence.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wt_persist_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('loadAppState returns empty state when file missing', () async {
    final state = await loadAppState(directory: tempDir);
    expect(state.history, isEmpty);
    expect(state.pushups.initialTestMax, isNull);
  });

  test('saveAppState writes JSON that loadAppState can read back', () async {
    final original = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 2),
    );
    await saveAppState(original, directory: tempDir);
    final roundTripped = await loadAppState(directory: tempDir);
    expect(roundTripped.pushups.initialTestMax, 8);
    expect(roundTripped.pushups.currentSessionIndex, 2);
  });

  test('saveAppState is atomic — partial writes do not corrupt on-disk state',
      () async {
    final first = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 5, currentSessionIndex: 0),
    );
    await saveAppState(first, directory: tempDir);

    final second = first.copyWith(
      pushups: const MethodState(initialTestMax: 10, currentSessionIndex: 3),
    );
    await saveAppState(second, directory: tempDir);

    // No temp file left behind
    final entries = tempDir.listSync().map((e) => e.path.split('/').last).toList();
    expect(entries, ['app_state.json']);

    final loaded = await loadAppState(directory: tempDir);
    expect(loaded.pushups.initialTestMax, 10);
  });
}
```

- [ ] **Step 2: Run — expect failure**

Run: `flutter test test/state/persistence_test.dart`
Expected: FAIL (import not found).

- [ ] **Step 3: Implement**

Create `lib/state/persistence.dart`:
```dart
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:workout_tracker/models/app_state.dart';

const _filename = 'app_state.json';
const _tempFilename = 'app_state.json.tmp';

Future<Directory> _defaultDir() async =>
    getApplicationDocumentsDirectory();

Future<AppState> loadAppState({Directory? directory}) async {
  final dir = directory ?? await _defaultDir();
  final file = File('${dir.path}/$_filename');
  if (!await file.exists()) return AppState.empty();
  final raw = await file.readAsString();
  if (raw.isEmpty) return AppState.empty();
  return AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

Future<void> saveAppState(AppState state, {Directory? directory}) async {
  final dir = directory ?? await _defaultDir();
  final tempFile = File('${dir.path}/$_tempFilename');
  final finalFile = File('${dir.path}/$_filename');
  await tempFile.writeAsString(jsonEncode(state.toJson()), flush: true);
  await tempFile.rename(finalFile.path);
}
```

- [ ] **Step 4: Run tests**

Run: `flutter test`
Expected: All pass.

- [ ] **Step 5: Commit**

```bash
jj commit -m "Add atomic JSON persistence for AppState"
```

---

## Task 8: App state notifier + providers

**Files:**
- Create: `lib/state/app_state_notifier.dart`
- Create: `lib/state/providers.dart`
- Create: `test/state/app_state_notifier_test.dart`

The notifier exposes mutations: `setInitialTestMax`, `setCurrentSessionIndex`, `finishSession`, `resetProgress`. Each mutation persists immediately.

Providers expose read-only derived values (current session for each method, rest hints).

- [ ] **Step 1: Write the failing test**

Create `test/state/app_state_notifier_test.dart`:
```dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/persistence.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wt_notifier_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('setInitialTestMax sets max, moves index to 0, persists', () async {
    final notifier = AppStateNotifier(AppState.empty(), directory: tempDir);
    await notifier.setInitialTestMax('pushups', 8);

    expect(notifier.state.pushups.initialTestMax, 8);
    expect(notifier.state.pushups.currentSessionIndex, 0);

    final reloaded = await loadAppState(directory: tempDir);
    expect(reloaded.pushups.initialTestMax, 8);
  });

  test('finishSession appends to history and advances index', () async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 2),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);

    final logged = LoggedSession(
      method: 'pushups',
      scheduleIndex: 2,
      startedAt: DateTime(2026, 4, 19, 7),
      completedAt: DateTime(2026, 4, 19, 7, 10),
      sets: const [LoggedSet(targetReps: 6, actualReps: 6)],
    );
    await notifier.finishSession(logged);

    expect(notifier.state.history, hasLength(1));
    expect(notifier.state.pushups.currentSessionIndex, 3);
  });

  test('finishSession sets completedAt when reaching scheduleLength', () async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 17),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);

    await notifier.finishSession(LoggedSession(
      method: 'pushups',
      scheduleIndex: 17,
      startedAt: DateTime.now(),
      completedAt: DateTime.now(),
      sets: const [LoggedSet(targetReps: 10, actualReps: 10)],
    ), scheduleLengthForMethod: 18);

    expect(notifier.state.pushups.currentSessionIndex, 18);
    expect(notifier.state.pushups.completedAt, isNotNull);
  });

  test('resetProgress zeros index and clears completedAt, keeps history', () async {
    final state = AppState.empty().copyWith(
      pushups: MethodState(
        initialTestMax: 8,
        currentSessionIndex: 18,
        completedAt: DateTime(2026, 4, 1),
      ),
      history: [
        LoggedSession(
          method: 'pushups',
          scheduleIndex: 0,
          startedAt: DateTime(2026, 3, 1),
          completedAt: DateTime(2026, 3, 1),
          sets: const [LoggedSet(targetReps: 2, actualReps: 2)],
        ),
      ],
    );
    final notifier = AppStateNotifier(state, directory: tempDir);

    await notifier.resetProgress('pushups');

    expect(notifier.state.pushups.currentSessionIndex, 0);
    expect(notifier.state.pushups.completedAt, isNull);
    expect(notifier.state.history, hasLength(1));
  });
}
```

- [ ] **Step 2: Run — expect failure**

Run: `flutter test test/state/app_state_notifier_test.dart`
Expected: FAIL (import not found).

- [ ] **Step 3: Implement the notifier**

Create `lib/state/app_state_notifier.dart`:
```dart
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/persistence.dart';

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier(super.initial, {Directory? directory}) : _directory = directory;

  final Directory? _directory;

  Future<void> _persist() => saveAppState(state, directory: _directory);

  Future<void> setInitialTestMax(String method, int max) async {
    state = _mutateMethod(
      method,
      (m) => m.copyWith(
        initialTestMax: max,
        currentSessionIndex: m.currentSessionIndex < 0 ? 0 : m.currentSessionIndex,
      ),
    );
    await _persist();
  }

  Future<void> setCurrentSessionIndex(String method, int index) async {
    state = _mutateMethod(method, (m) => m.copyWith(currentSessionIndex: index));
    await _persist();
  }

  Future<void> finishSession(
    LoggedSession logged, {
    int? scheduleLengthForMethod,
  }) async {
    final newHistory = [...state.history, logged];
    state = state.copyWith(history: newHistory);
    state = _mutateMethod(logged.method, (m) {
      final nextIndex = m.currentSessionIndex + 1;
      final justFinished = scheduleLengthForMethod != null &&
          nextIndex >= scheduleLengthForMethod;
      return m.copyWith(
        currentSessionIndex: nextIndex,
        completedAt: justFinished ? DateTime.now() : m.completedAt,
      );
    });
    await _persist();
  }

  Future<void> resetProgress(String method) async {
    state = _mutateMethod(
      method,
      (m) => m.copyWith(currentSessionIndex: 0, completedAt: null),
    );
    await _persist();
  }

  AppState _mutateMethod(String method, MethodState Function(MethodState) fn) {
    switch (method) {
      case 'pushups':
        return state.copyWith(pushups: fn(state.pushups));
      case 'pullups':
        return state.copyWith(pullups: fn(state.pullups));
      default:
        throw ArgumentError('Unknown method: $method');
    }
  }
}
```

- [ ] **Step 4: Run notifier tests**

Run: `flutter test test/state/app_state_notifier_test.dart`
Expected: All pass.

- [ ] **Step 5: Implement providers**

Create `lib/state/providers.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/data/pullups_schedule.dart';
import 'package:workout_tracker/data/pushups_schedule.dart';
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/persistence.dart';

final appStateProvider =
    StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  // Overridden in main.dart after async load.
  return AppStateNotifier(AppState.empty());
});

final pushupsTableProvider = Provider<List<List<ScheduleSession>>>(
  (ref) => pushupsSchedule,
);
final pullupsTableProvider = Provider<List<List<ScheduleSession>>>(
  (ref) => pullupsSchedule,
);

final pushupsBoundariesProvider =
    Provider<List<int>>((ref) => pushupsBoundaries);
final pullupsBoundariesProvider =
    Provider<List<int>>((ref) => pullupsBoundaries);

class MethodView {
  final int? testMax;
  final int currentIndex;
  final int column;
  final int scheduleLength;
  final bool isComplete;
  final ScheduleSession? currentSession;
  final DateTime? lastCompletedAt;

  const MethodView({
    required this.testMax,
    required this.currentIndex,
    required this.column,
    required this.scheduleLength,
    required this.isComplete,
    required this.currentSession,
    required this.lastCompletedAt,
  });
}

MethodView _buildMethodView({
  required MethodState methodState,
  required String method,
  required List<List<ScheduleSession>> table,
  required List<int> boundaries,
  required List<LoggedSession> history,
}) {
  if (methodState.initialTestMax == null) {
    return MethodView(
      testMax: null,
      currentIndex: -1,
      column: 0,
      scheduleLength: 0,
      isComplete: false,
      currentSession: null,
      lastCompletedAt: null,
    );
  }
  final col = columnFor(methodState.initialTestMax!, boundaries);
  final len = scheduleLength(table: table, column: col);
  final idx = methodState.currentSessionIndex;
  final complete = idx >= len;
  final session = (idx >= 0 && !complete)
      ? sessionAt(table: table, column: col, index: idx)
      : null;
  final last = history
      .where((s) => s.method == method)
      .fold<DateTime?>(
        null,
        (acc, s) => acc == null || s.completedAt.isAfter(acc) ? s.completedAt : acc,
      );
  return MethodView(
    testMax: methodState.initialTestMax,
    currentIndex: idx,
    column: col,
    scheduleLength: len,
    isComplete: complete,
    currentSession: session,
    lastCompletedAt: last,
  );
}

final pushupsViewProvider = Provider<MethodView>((ref) {
  final state = ref.watch(appStateProvider);
  return _buildMethodView(
    methodState: state.pushups,
    method: 'pushups',
    table: ref.watch(pushupsTableProvider),
    boundaries: ref.watch(pushupsBoundariesProvider),
    history: state.history,
  );
});

final pullupsViewProvider = Provider<MethodView>((ref) {
  final state = ref.watch(appStateProvider);
  return _buildMethodView(
    methodState: state.pullups,
    method: 'pullups',
    table: ref.watch(pullupsTableProvider),
    boundaries: ref.watch(pullupsBoundariesProvider),
    history: state.history,
  );
});

// Loads state from disk, returns a ProviderScope override to apply in main.
Future<Override> loadAppStateOverride() async {
  final loaded = await loadAppState();
  return appStateProvider.overrideWith((ref) => AppStateNotifier(loaded));
}
```

- [ ] **Step 6: Run all tests + analyze**

Run: `flutter test` and `flutter analyze`
Expected: all tests pass, no analyzer issues.

- [ ] **Step 7: Commit**

```bash
jj commit -m "Add AppStateNotifier and Riverpod providers"
```

---

## Task 9: Wire providers in `main.dart`

**Files:**
- Modify: `lib/main.dart`

- [ ] **Step 1: Replace `main.dart`**

Replace `lib/main.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final override = await loadAppStateOverride();
  runApp(ProviderScope(
    overrides: [override],
    child: const WorkoutTrackerApp(),
  ));
}

class WorkoutTrackerApp extends StatelessWidget {
  const WorkoutTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Tracker',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const HomeScreen(),
    );
  }
}
```

Note: this imports `home_screen.dart` which doesn't exist yet — the app will fail to build until Task 10 lands. That's fine; analyze and test will flag it, and Task 10 resolves it. Skip running `flutter run` until Task 11.

- [ ] **Step 2: Commit**

```bash
jj commit -m "Wire ProviderScope with loaded AppState"
```

---

## Task 10: MethodCard widget

**Files:**
- Create: `lib/ui/widgets/method_card.dart`

- [ ] **Step 1: Implement the widget**

Create `lib/ui/widgets/method_card.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:workout_tracker/state/providers.dart';

class MethodCard extends StatelessWidget {
  final String title;
  final MethodView view;
  final VoidCallback? onTap;
  final VoidCallback? onSetupTap;

  const MethodCard({
    super.key,
    required this.title,
    required this.view,
    this.onTap,
    this.onSetupTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (view.testMax == null) {
      return Card(
        child: InkWell(
          onTap: onSetupTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text('Tap to set up', style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward),
              ],
            ),
          ),
        ),
      );
    }

    if (view.isComplete) {
      return Card(
        child: InkWell(
          onTap: onSetupTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('Program complete', style: textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text('Tap to reset', style: textTheme.bodySmall),
              ],
            ),
          ),
        ),
      );
    }

    final session = view.currentSession!;
    final lastText = _lastText(view.lastCompletedAt, DateTime.now());
    final restSuggested = view.lastCompletedAt != null &&
        DateTime.now().difference(view.lastCompletedAt!).inHours < 24;
    final hint = restSuggested ? 'recommended rest' : 'ready';
    final hintColor = restSuggested ? Colors.amber[800] : Colors.green[700];

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(session.label, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('Last session: $lastText', style: textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(hint, style: textTheme.bodyMedium?.copyWith(color: hintColor)),
            ],
          ),
        ),
      ),
    );
  }

  static String _lastText(DateTime? last, DateTime now) {
    if (last == null) return 'never';
    final diff = now.difference(last);
    if (diff.inHours < 24 && now.day == last.day) return 'today';
    if (diff.inDays < 2) return 'yesterday';
    return '${diff.inDays} days ago';
  }
}
```

- [ ] **Step 2: Analyze**

Run: `flutter analyze lib/ui/widgets/method_card.dart`
Expected: `No issues found!`

- [ ] **Step 3: Commit**

```bash
jj commit -m "Add MethodCard widget"
```

---

## Task 11: Home screen

**Files:**
- Create: `lib/ui/home_screen.dart`
- Create: `test/widget/setup_flow_test.dart`

- [ ] **Step 1: Write the failing widget test**

Create `test/widget/setup_flow_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/home_screen.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wt_home_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  Widget buildApp(AppState initial) => ProviderScope(
        overrides: [
          appStateProvider.overrideWith(
            (ref) => AppStateNotifier(initial, directory: tempDir),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      );

  testWidgets('unconfigured home shows both methods as "Tap to set up"',
      (tester) async {
    await tester.pumpWidget(buildApp(AppState.empty()));
    await tester.pumpAndSettle();
    expect(find.text('Pushups'), findsOneWidget);
    expect(find.text('Pullups'), findsOneWidget);
    expect(find.text('Tap to set up'), findsNWidgets(2));
  });

  testWidgets('configured home shows the current milestone', (tester) async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 0),
    );
    await tester.pumpWidget(buildApp(state));
    await tester.pumpAndSettle();
    expect(find.text('Week 1 · Day 1'), findsOneWidget);
    expect(find.textContaining('Last session: never'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run — expect failure**

Run: `flutter test test/widget/setup_flow_test.dart`
Expected: FAIL (`home_screen.dart` not found).

- [ ] **Step 3: Implement `HomeScreen`**

Create `lib/ui/home_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/history_screen.dart';
import 'package:workout_tracker/ui/session_screen.dart';
import 'package:workout_tracker/ui/settings_screen.dart';
import 'package:workout_tracker/ui/widgets/method_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pushups = ref.watch(pushupsViewProvider);
    final pullups = ref.watch(pullupsViewProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MethodCard(
            title: 'Pushups',
            view: pushups,
            onTap: pushups.currentSession == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SessionScreen(method: 'pushups'),
                    )),
            onSetupTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(height: 16),
          MethodCard(
            title: 'Pullups',
            view: pullups,
            onTap: pullups.currentSession == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SessionScreen(method: 'pullups'),
                    )),
            onSetupTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
```

This file imports `session_screen.dart`, `settings_screen.dart`, `history_screen.dart` which don't exist yet. Create minimal stubs so the widget test runs:

Create `lib/ui/session_screen.dart`:
```dart
import 'package:flutter/material.dart';

class SessionScreen extends StatelessWidget {
  final String method;
  const SessionScreen({super.key, required this.method});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text('Session: $method')));
}
```

Create `lib/ui/settings_screen.dart`:
```dart
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Settings')));
}
```

Create `lib/ui/history_screen.dart`:
```dart
import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('History')));
}
```

- [ ] **Step 4: Run the widget test**

Run: `flutter test test/widget/setup_flow_test.dart`
Expected: All pass.

- [ ] **Step 5: Commit**

```bash
jj commit -m "Add HomeScreen with MethodCards and screen stubs"
```

---

## Task 12: Settings screen

**Files:**
- Modify: `lib/ui/settings_screen.dart`

- [ ] **Step 1: Replace the stub with the real screen**

Replace `lib/ui/settings_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/state/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MethodSettings(
            title: 'Pushups',
            method: 'pushups',
            initialTestMax: state.pushups.initialTestMax,
            currentIndex: state.pushups.currentSessionIndex,
          ),
          const SizedBox(height: 24),
          _MethodSettings(
            title: 'Pullups',
            method: 'pullups',
            initialTestMax: state.pullups.initialTestMax,
            currentIndex: state.pullups.currentSessionIndex,
          ),
        ],
      ),
    );
  }
}

class _MethodSettings extends ConsumerStatefulWidget {
  final String title;
  final String method;
  final int? initialTestMax;
  final int currentIndex;

  const _MethodSettings({
    required this.title,
    required this.method,
    required this.initialTestMax,
    required this.currentIndex,
  });

  @override
  ConsumerState<_MethodSettings> createState() => _MethodSettingsState();
}

class _MethodSettingsState extends ConsumerState<_MethodSettings> {
  late final TextEditingController _maxController;
  late final TextEditingController _indexController;
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _maxController = TextEditingController(
      text: widget.initialTestMax?.toString() ?? '',
    );
    _indexController = TextEditingController(
      text: widget.currentIndex.toString(),
    );
  }

  @override
  void dispose() {
    _maxController.dispose();
    _indexController.dispose();
    super.dispose();
  }

  Future<void> _saveMax() async {
    final parsed = int.tryParse(_maxController.text);
    if (parsed == null || parsed < 0) return;
    await ref
        .read(appStateProvider.notifier)
        .setInitialTestMax(widget.method, parsed);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved')),
      );
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset progress?'),
        content: Text(
          'Jump ${widget.title.toLowerCase()} back to Week 1 · Day 1. '
          'History is preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appStateProvider.notifier).resetProgress(widget.method);
    }
  }

  Future<void> _saveIndex() async {
    final parsed = int.tryParse(_indexController.text);
    if (parsed == null || parsed < 0) return;
    await ref
        .read(appStateProvider.notifier)
        .setCurrentSessionIndex(widget.method, parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _maxController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Initial test max reps',
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(onPressed: _saveMax, child: const Text('Save')),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _confirmReset,
          child: const Text('Reset progress'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => _showAdvanced = !_showAdvanced),
          child: Text(_showAdvanced ? 'Hide advanced' : 'Advanced'),
        ),
        if (_showAdvanced)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _indexController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jump to session index (0-based)',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(onPressed: _saveIndex, child: const Text('Jump')),
            ],
          ),
      ],
    );
  }
}
```

- [ ] **Step 2: Extend the setup flow test with entering a max**

Open `test/widget/setup_flow_test.dart` and add a third test AFTER the two existing ones, inside the same `main()`:
```dart
  testWidgets('entering a max populates the home card on return', (tester) async {
    await tester.pumpWidget(buildApp(AppState.empty()));
    await tester.pumpAndSettle();

    // Tap the unconfigured Pushups card → opens Settings
    await tester.tap(find.text('Pushups'));
    await tester.pumpAndSettle();

    // Enter 8 in the first 'Initial test max reps' field (Pushups is first)
    final maxFields = find.widgetWithText(TextField, 'Initial test max reps');
    await tester.enterText(maxFields.first, '8');
    final saveButtons = find.widgetWithText(FilledButton, 'Save');
    await tester.tap(saveButtons.first);
    await tester.pumpAndSettle();

    // Navigate back to home
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Week 1 · Day 1'), findsOneWidget);
  });
```

- [ ] **Step 3: Run the widget tests**

Run: `flutter test test/widget/setup_flow_test.dart`
Expected: All pass.

- [ ] **Step 4: Commit**

```bash
jj commit -m "Add Settings screen (max, reset, advanced index)"
```

---

## Task 13: Session screen — checklist + actual reps dialog

**Files:**
- Create: `lib/ui/widgets/actual_reps_dialog.dart`
- Modify: `lib/ui/session_screen.dart`

- [ ] **Step 1: Implement `ActualRepsDialog`**

Create `lib/ui/widgets/actual_reps_dialog.dart`:
```dart
import 'package:flutter/material.dart';

Future<int?> showActualRepsDialog(
  BuildContext context, {
  required int target,
  required bool isMaxOut,
  int? current,
}) {
  final controller = TextEditingController(
    text: (current ?? target).toString(),
  );
  return showDialog<int>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(isMaxOut ? 'Max-out set — how many?' : 'Actual reps'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: 'Target: $target'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final parsed = int.tryParse(controller.text);
            if (parsed != null && parsed >= 0) {
              Navigator.of(context).pop(parsed);
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
```

- [ ] **Step 2: Replace the `SessionScreen` stub**

Replace `lib/ui/session_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/widgets/actual_reps_dialog.dart';

class SessionScreen extends ConsumerStatefulWidget {
  final String method;
  const SessionScreen({super.key, required this.method});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final Map<int, int> _actualReps = {};
  late final DateTime _startedAt = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final view = widget.method == 'pushups'
        ? ref.watch(pushupsViewProvider)
        : ref.watch(pullupsViewProvider);
    final session = view.currentSession;
    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Session')),
        body: const Center(child: Text('No session — go set up in Settings.')),
      );
    }

    final title = widget.method == 'pushups' ? 'Pushups' : 'Pullups';
    return Scaffold(
      appBar: AppBar(title: Text('$title · ${session.label}')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: session.sets.length,
        itemBuilder: (context, i) {
          final set = session.sets[i];
          final done = _actualReps.containsKey(i);
          final actual = _actualReps[i];

          return Card(
            child: ListTile(
              leading: Checkbox(
                value: done,
                onChanged: (_) => _toggleSet(i, set.targetReps, set.isMaxOut),
              ),
              title: Text(
                set.isMaxOut
                    ? 'Set ${i + 1} — max out (target ${set.targetReps}+)'
                    : 'Set ${i + 1} — target ${set.targetReps} reps',
              ),
              subtitle: done && actual != set.targetReps
                  ? Text('actual: $actual')
                  : null,
              onLongPress: () => _editActual(i, set.targetReps, set.isMaxOut),
            ),
          );
        },
      ),
    );
  }

  Future<void> _toggleSet(int index, int target, bool isMaxOut) async {
    if (_actualReps.containsKey(index)) {
      setState(() => _actualReps.remove(index));
      return;
    }
    if (isMaxOut) {
      final entered = await showActualRepsDialog(
        context,
        target: target,
        isMaxOut: true,
      );
      if (entered == null) return;
      setState(() => _actualReps[index] = entered);
      return;
    }
    setState(() => _actualReps[index] = target);
  }

  Future<void> _editActual(int index, int target, bool isMaxOut) async {
    final entered = await showActualRepsDialog(
      context,
      target: target,
      isMaxOut: isMaxOut,
      current: _actualReps[index],
    );
    if (entered == null) return;
    setState(() => _actualReps[index] = entered);
  }
}
```

- [ ] **Step 3: Analyze**

Run: `flutter analyze`
Expected: `No issues found!`

- [ ] **Step 4: Commit**

```bash
jj commit -m "Add session checklist with actual-reps dialog"
```

---

## Task 14: Session screen — rest progress bar

**Files:**
- Create: `lib/ui/widgets/rest_progress_bar.dart`
- Modify: `lib/ui/session_screen.dart`

- [ ] **Step 1: Implement the rest progress bar**

Create `lib/ui/widgets/rest_progress_bar.dart`:
```dart
import 'dart:async';

import 'package:flutter/material.dart';

class RestProgressBar extends StatefulWidget {
  final int durationSeconds;
  const RestProgressBar({super.key, required this.durationSeconds});

  @override
  State<RestProgressBar> createState() => _RestProgressBarState();
}

class _RestProgressBarState extends State<RestProgressBar> {
  Timer? _ticker;
  DateTime? _startedAt;
  Duration _elapsed = Duration.zero;
  bool _running = false;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _ticker?.cancel();
      setState(() {
        _running = false;
        _elapsed = Duration.zero;
        _startedAt = null;
      });
      return;
    }
    _startedAt = DateTime.now();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted) return;
      setState(() => _elapsed = DateTime.now().difference(_startedAt!));
    });
    setState(() => _running = true);
  }

  @override
  Widget build(BuildContext context) {
    final total = Duration(seconds: widget.durationSeconds);
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_elapsed.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final seconds = _elapsed.inSeconds;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LinearProgressIndicator(value: _running ? progress : 0.0),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                _running
                    ? 'Rest: ${seconds}s / ${widget.durationSeconds}s'
                    : 'Rest timer idle',
              ),
            ),
            FilledButton(
              onPressed: _toggle,
              child: Text(_running ? 'Cancel' : 'Pause'),
            ),
          ],
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Wire it into the session screen**

In `lib/ui/session_screen.dart`, add the import at the top:
```dart
import 'package:workout_tracker/ui/widgets/rest_progress_bar.dart';
```

Replace the `Scaffold` in the `build` method's non-null-session branch with:
```dart
    final title = widget.method == 'pushups' ? 'Pushups' : 'Pullups';
    final firstIncompleteIndex = _firstIncompleteIndex(session.sets.length);
    final restSeconds = firstIncompleteIndex == null
        ? session.sets.last.restSeconds
        : session.sets[firstIncompleteIndex].restSeconds;

    return Scaffold(
      appBar: AppBar(title: Text('$title · ${session.label}')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: session.sets.length,
              itemBuilder: (context, i) {
                final set = session.sets[i];
                final done = _actualReps.containsKey(i);
                final actual = _actualReps[i];

                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: done,
                      onChanged: (_) =>
                          _toggleSet(i, set.targetReps, set.isMaxOut),
                    ),
                    title: Text(
                      set.isMaxOut
                          ? 'Set ${i + 1} — max out (target ${set.targetReps}+)'
                          : 'Set ${i + 1} — target ${set.targetReps} reps',
                    ),
                    subtitle: done && actual != set.targetReps
                        ? Text('actual: $actual')
                        : null,
                    onLongPress: () =>
                        _editActual(i, set.targetReps, set.isMaxOut),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: RestProgressBar(
              key: ValueKey(restSeconds),
              durationSeconds: restSeconds,
            ),
          ),
        ],
      ),
    );
```

Also add the `_firstIncompleteIndex` helper to `_SessionScreenState`:
```dart
  int? _firstIncompleteIndex(int total) {
    for (var i = 0; i < total; i++) {
      if (!_actualReps.containsKey(i)) return i;
    }
    return null;
  }
```

- [ ] **Step 3: Analyze**

Run: `flutter analyze`
Expected: `No issues found!`

- [ ] **Step 4: Commit**

```bash
jj commit -m "Add rest progress bar to session screen"
```

---

## Task 15: Session screen — finish + full-flow widget test

**Files:**
- Modify: `lib/ui/session_screen.dart`
- Create: `test/widget/session_flow_test.dart`

- [ ] **Step 1: Write the failing widget test**

Create `test/widget/session_flow_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/home_screen.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wt_session_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  testWidgets('completing all sets and tapping finish advances the index',
      (tester) async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 0),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appStateProvider.overrideWith((ref) => notifier)],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Open the Pushups session
    await tester.tap(find.text('Pushups'));
    await tester.pumpAndSettle();

    // Tick all non-max-out sets (all but the last, which needs a dialog)
    final checkboxes = find.byType(Checkbox);
    final count = tester.widgetList(checkboxes).length;
    for (var i = 0; i < count - 1; i++) {
      await tester.tap(checkboxes.at(i));
      await tester.pumpAndSettle();
    }

    // Tick the last (max-out) set — opens dialog, accept default
    await tester.tap(checkboxes.at(count - 1));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    // Tap Finish
    await tester.tap(find.widgetWithText(FilledButton, 'Finish session'));
    await tester.pumpAndSettle();

    expect(notifier.state.pushups.currentSessionIndex, 1);
    expect(notifier.state.history, hasLength(1));
  });
}
```

- [ ] **Step 2: Extend `session_screen.dart` with Finish logic**

Add these imports at the top of `lib/ui/session_screen.dart`:
```dart
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/models/schedule.dart';
```

Replace the bottom `Padding(... RestProgressBar ...)` in the build method with a widget that swaps between the timer and the finish button depending on completion:
```dart
          Padding(
            padding: const EdgeInsets.all(16),
            child: _allSetsDone(session.sets.length)
                ? SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _finish(session),
                      child: const Text('Finish session'),
                    ),
                  )
                : RestProgressBar(
                    key: ValueKey(restSeconds),
                    durationSeconds: restSeconds,
                  ),
          ),
```

Add these helpers to `_SessionScreenState`:
```dart
  bool _allSetsDone(int total) => _actualReps.length == total;

  Future<void> _finish(ScheduleSession session) async {
    final view = widget.method == 'pushups'
        ? ref.read(pushupsViewProvider)
        : ref.read(pullupsViewProvider);
    final table = widget.method == 'pushups'
        ? ref.read(pushupsTableProvider)
        : ref.read(pullupsTableProvider);

    final logged = LoggedSession(
      method: widget.method,
      scheduleIndex: view.currentIndex,
      startedAt: _startedAt,
      completedAt: DateTime.now(),
      sets: [
        for (var i = 0; i < session.sets.length; i++)
          LoggedSet(
            targetReps: session.sets[i].targetReps,
            actualReps: _actualReps[i] ?? session.sets[i].targetReps,
          ),
      ],
    );

    await ref.read(appStateProvider.notifier).finishSession(
          logged,
          scheduleLengthForMethod:
              scheduleLength(table: table, column: view.column),
        );
    if (mounted) Navigator.of(context).pop();
  }
```

- [ ] **Step 3: Run the tests**

Run: `flutter test`
Expected: all pass, including the new `session_flow_test.dart`.

- [ ] **Step 4: Commit**

```bash
jj commit -m "Add Finish session flow + widget test"
```

---

## Task 16: History screen

**Files:**
- Modify: `lib/ui/history_screen.dart`

- [ ] **Step 1: Replace the stub**

Replace `lib/ui/history_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = [...ref.watch(appStateProvider).history]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.isEmpty
          ? const Center(child: Text('No sessions yet'))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, i) {
                final s = history[i];
                final title =
                    '${_methodLabel(s.method)} · session ${s.scheduleIndex + 1}';
                final date = DateFormat('MMM d, HH:mm').format(s.completedAt);
                return ListTile(
                  title: Text(title),
                  subtitle: Text('$date · ${s.totalActualReps} reps total'),
                  onTap: () => _showDetail(context, s),
                );
              },
            ),
    );
  }

  String _methodLabel(String method) =>
      method == 'pushups' ? 'Pushups' : 'Pullups';

  void _showDetail(BuildContext context, LoggedSession s) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_methodLabel(s.method)} · session ${s.scheduleIndex + 1}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < s.sets.length; i++)
              Text(
                'Set ${i + 1}: target ${s.sets[i].targetReps}, actual ${s.sets[i].actualReps}',
              ),
            const SizedBox(height: 12),
            Text('Total reps: ${s.totalActualReps}'),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Analyze + test**

Run: `flutter analyze` and `flutter test`
Expected: all pass.

- [ ] **Step 3: Commit**

```bash
jj commit -m "Add History screen with detail modal"
```

---

## Task 17: Manual QA & handoff

**Files:**
- (no code changes)

- [ ] **Step 1: Manual QA checklist — user runs `flutter run` on an Android device/emulator**

Ask the user to run outside the sandbox:
```bash
flutter run -d <their-device>
```

Then verify the following by hand:

1. First launch: both method cards show "Tap to set up".
2. Tap Pushups → Settings → enter `8` → Save → back. Card now shows `Week 1 · Day 1 · Last session: never · ready`.
3. Tap the Pushups card → Session screen with 5 sets. Tick first four (non-max-out). Tick last — dialog appears, enter `8`, Save.
4. "Finish session" appears. Tap it. Return to home. Card now says `Week 1 · Day 2`. Last-session hint says `today`, rest hint shows `recommended rest`.
5. Reopen the app → previous state restored (sessions persisted).
6. Long-press any set during a later session → dialog appears with target in label, allows entering a lower/higher number.
7. Tap Pause during a session → progress bar starts filling. Tap Cancel → resets.
8. Settings → "Reset progress" for pushups → confirm. Card shows `Week 1 · Day 1` again. History screen still shows previous sessions.
9. Settings → expand Advanced → Jump to session index `17` → Save → return. Card shows the last session's label.
10. Complete the last session → card now shows "Program complete — tap to reset".

- [ ] **Step 2: Final check**

Run in the sandbox:
```bash
flutter analyze && flutter test
```
Expected: no issues, all tests pass.

- [ ] **Step 3: Final commit**

If any polish changes were needed:
```bash
jj commit -m "Polish: fixes from manual QA"
```

---

## Summary

17 tasks, each producing a working, committed increment. Rough ordering:

- Tasks 1–3: scaffold + data models
- Tasks 4–6: schedule lookup + data tables
- Tasks 7–9: persistence, state, main wiring
- Tasks 10–12: home + cards + settings
- Tasks 13–15: session flow
- Task 16: history
- Task 17: manual QA

Each task commits separately so review is easy and rollback is granular.
