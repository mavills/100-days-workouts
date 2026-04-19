# Workout Tracker — Design Spec

**Date:** 2026-04-19
**Target:** Android (Flutter), fully local, single-user, personal tool

## Purpose

A light-weight Flutter app for tracking pushup and pullup training progressions.
The user arrives at the calisthenics spot in the morning, opens the app, and
immediately sees where they are in each program and what to do next — without
having to navigate to two separate websites and remember where they left off.

Inspired by the programs at hundredpushups.com and 50pullups.com, but the app
is self-contained: its embedded schedule matches the spirit of those programs,
derived from the user's initial test result.

## Non-goals

- Notifications / reminders
- Graphs or charts (history list is enough)
- Export / backup UI
- Multiple profiles / accounts
- Dark mode toggle (follow system)
- Localization (English only)
- Any server / sync / cloud component

## Core design decisions

1. **Guided but flexible.** The app prescribes a session (sets, target reps,
   rest), but each set can be overridden with the actual reps done.
2. **Passive log with optional ambient rest timer.** A session is a checklist.
   A single "Pause" button at the bottom starts a progress bar that fills over
   the current set's rest duration — user-initiated, never automatic.
3. **Inform, don't block.** Rest-day recommendations are shown as hints, never
   enforced.
4. **Flat session sequence.** The program is a linear list of sessions;
   "Week / Day" labels are milestones, not gates. You complete one, you get
   the next.
5. **Unified home screen.** Both methods visible at once as two cards.
6. **Done screen at the end.** After the last session, the method card shows
   completion; user can reset and restart with a new test result.

## Architecture

Three layers:

### Schedule data (pure Dart constants)

Per method, a constant table mapping `(initialTestColumn, scheduleIndex)` to
a `ScheduleSession`. `initialTestColumn` is derived from the user's stored
`initialTestMax` via fixed bucket boundaries (approximate pushups example:
`<6`, `6-10`, `11-20`, `21+`); exact boundaries, session counts, and reps are
chosen during implementation to match the spirit of the source sites. The
flat `scheduleIndex` runs `0..N-1` over the full program (typically 6 weeks ×
3 days per method, but the schedule table is the source of truth).

Target reps for the current session are looked up at render time, so changing
the initial test max in settings shifts future target reps without touching
`currentSessionIndex`.

### State & persistence (Riverpod + single JSON file)

One file, `app_state.json`, in the app's documents dir, holds the entire
persisted state. Loaded once at startup into a Riverpod notifier; written on
every state change that should survive a restart (settings changes, finishing
a session).

In-progress session state (which sets are ticked, overridden actual reps) is
held only in memory. Backing out of a session or killing the app discards
in-progress ticks — deliberate trade-off to keep the state model trivial.

### UI (Flutter widgets, Material 3)

Four screens: Home, Session, Settings, History. No animations beyond defaults;
system theme (light/dark) followed automatically.

## Data model

```dart
// Constant, per method
class ScheduleSession {
  final int week;       // 1..6, label only
  final int day;        // 1..3, label only
  final List<SetSpec> sets;
}
class SetSpec {
  final int targetReps;
  final bool isMaxOut;   // the "as many as possible" slot
  final int restSeconds; // for the Pause timer
}

// Persisted
class MethodState {
  int? initialTestMax;         // null until user configures
  int currentSessionIndex;     // -1 = not started, N = completed
  DateTime? completedAt;
}
class LoggedSession {
  final String method;         // 'pushups' | 'pullups'
  final int scheduleIndex;
  final DateTime startedAt;
  final DateTime completedAt;
  final List<LoggedSet> sets;
}
class LoggedSet {
  final int targetReps;        // snapshot at the time
  final int actualReps;        // defaults to targetReps; overridable
}
class AppState {
  MethodState pushups;
  MethodState pullups;
  List<LoggedSession> history;
}
```

`LoggedSession.sets` snapshot the target at the time, so historical records
remain accurate even if the user re-tests and the schedule shifts.

## Screens

### Home

Two method cards stacked. Each shows:

- Method name ("Pushups" / "Pullups")
- Milestone label: `Week 3 · Day 2` (derived from `scheduleIndex`)
- Last-session hint: `Last session: 2 days ago` / `today` / `never`
- Rest hint: `recommended rest` (amber) if <24h since last completed session,
  otherwise `ready`
- Tap card → Session screen

States per card:
- **Unconfigured** (`initialTestMax == null`): card displays "Tap to set up" →
  Settings for that method.
- **Active:** normal rendering as above.
- **Complete** (`currentSessionIndex == scheduleLength`): card displays
  "Program complete — tap to reset" → Settings reset flow.

Header/footer: gear icon → Settings; clock icon → History.

### Session

Title: `Pushups · Week 3 · Day 2`.

Body: list of sets as rows. Each row shows `Set N — target X reps` with a
checkbox.

- Tap the row → mark set complete with `actualReps = targetReps`.
- Long-press the row → prompt for actual rep count (numeric keypad).
- Max-out sets are shown as `Set N — max out (target X+)` and always require
  entering the actual rep count via long-press or equivalent explicit action.

Sticky footer (two states):

- **Sets remaining:** a flat "Pause" button. Tap once = starts an ambient
  progress bar filling left-to-right over the current set's `restSeconds`.
  The bar runs to 100% and stays. Tap again = cancel / reset.
- **All sets ticked:** footer becomes "Finish session" — writes the
  `LoggedSession` to history, increments `currentSessionIndex`, returns to
  Home. If `currentSessionIndex` reaches the end, sets `completedAt`.

### Settings

Two sections, one per method. Each section contains:

- **Initial test max** — number input, persists on change
- **Reset progress** — button, confirmation prompt, sets `currentSessionIndex
  = 0` and `completedAt = null`. Does NOT delete history.
- **Advanced: jump to session #** — hidden behind a disclosure triangle,
  lets the user manually set `currentSessionIndex` to re-sync after drifting
  off-plan

### History

Reverse-chronological list of `LoggedSession`s.

- Row: `Pushups · Week 3 · Day 2 · Apr 17 · 24 reps total` (sum of
  `actualReps`)
- Tap row → detail modal showing each set with target vs. actual

## Key flows

### First launch

Both cards show "Tap to set up" → Settings → user enters initial max → return
to Home → cards now show `Week 1 · Day 1 · never trained · ready`.

### Completing a session

1. User taps Pushups card → Session screen opens at
   `schedule[currentSessionIndex]`.
2. User ticks sets (optionally long-pressing to override actuals).
3. User taps "Finish session".
4. A `LoggedSession` is appended to `history`, `currentSessionIndex` is
   incremented, state is persisted.
5. If `currentSessionIndex == scheduleLength`, `completedAt` is set.
6. Return to Home; Pushups card now reflects the new state.

### Re-test

Settings → edit initial test max → persisted immediately. Target reps on
upcoming sessions recompute (they're derived from the stored max at render
time). `currentSessionIndex` unchanged. Past history entries unchanged (their
targets were snapshotted at log time).

### Reset

Settings → "Reset progress" → confirmation → `currentSessionIndex = 0`,
`completedAt = null`, history preserved.

### Rest-hint logic

`hintFor(method) = "recommended rest"` if there exists a `LoggedSession` for
that method with `completedAt` within the last 24 hours; otherwise `"ready"`.
Purely display-layer; does not gate actions.

## Persistence strategy

Single JSON file `app_state.json` in the app's documents dir
(`path_provider.getApplicationDocumentsDirectory()`).

- Loaded once at startup into the `AppStateNotifier`.
- Written on every committed state change (setup, finish session, reset,
  re-test). In-progress tick state is NOT persisted.
- Writes are atomic via write-to-temp-and-rename.
- No migrations planned; a top-level `version` field is included for future
  use.

## Testing strategy

- **Unit tests** for pure logic:
  - Initial test max → column bucket → target reps lookup
  - State reducer: `finishSession` increments index, snapshots sets, sets
    `completedAt` at the end
  - Rest-hint derivation from history timestamps
- **Widget tests** for two critical flows:
  - Home → tap card → Session screen → tick all sets → Finish → Home card
    advances
  - Empty state → Settings → enter max → Home card populates
- No integration tests, no backend, no network mocking.

## Out of scope for v1 (deferred)

All of these could be added later without changing the core data model:

- Rest-timer configuration per user (currently per-set from schedule)
- Push notifications / morning reminders
- History charts
- Export / import of the JSON file
- Additional methods (squats, dips, etc.) — data model already supports this;
  UI would need a third card
