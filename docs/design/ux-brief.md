# Workout Tracker — UX Design Brief

This is a brief for a designer to produce visual mockups of a small Android
app. The app already works functionally. This document describes **what the
app does and how it flows**, not how it's built. The goal is a visual
design that makes the existing functionality feel calm, personal, and
effortless to use in the moment.

---

## Who it's for

A single user. Me. No auth, no accounts, no sharing. I arrive at a
calisthenics park in the morning, one-handed, phone in the other hand, and
want the app to tell me what to do without me having to remember where I
left off or navigate a website.

## The vibe

- **Lightweight.** The app is a tool, not a coach. It should feel like a
  pocket notebook, not a fitness platform. No streaks, no encouragement
  copy, no trophies, no graphs.
- **Calm.** Muted palette preferred. No alarming reds, no "level up"
  fanfare. The app should feel at home in a quiet park at 7am.
- **Personal.** Typography can be expressive. The app is used by one
  person, so one-of-one touches are welcome — but never at the cost of
  readability at arm's length.
- **Android-native enough.** Material 3 conventions are fine as a
  starting point, but don't feel obligated to ship stock Material. Custom
  is welcome as long as common gestures (back, scroll, dismissable
  sheets) still feel obvious.

## Constraints

- Portrait orientation only.
- Android phone sizes (OnePlus 11 is the reference device: ~6.7" screen).
- Follows system light / dark mode — design for both.
- English only.
- Entirely offline. There are no loading spinners, no network states, no
  sync indicators. Everything is instantaneous.

---

## What the app tracks

Two training programs, independent of each other:

- **Pushups** — progression based on the "Hundred Pushups" program
- **Pullups** — progression based on the "Fifty Pullups" program

Each program is a flat sequence of sessions. A session is a short set of
sets (usually 5), each with a target rep count and a short rest between.
The last set of each session is a "max-out" set ("do as many as you
can"). Rest between sets is typically 60s (pushups) or 90s (pullups).

The app knows which session comes next for each method, tracks what was
done, and shows the user's position in the program as a `Week X · Day Y`
label. These labels are cosmetic milestones — the user just does the
next session whenever they show up.

---

## The four screens

### 1. Home

The first and most important screen. Opens directly when you launch the
app. Shows at a glance where you are in both programs.

**Always visible:**
- App title / identity (cosmetic, could be minimal or absent if the
  screen speaks for itself)
- Two stacked cards — one for Pushups, one for Pullups
- Entry point to History (past sessions)
- Entry point to Settings (configure the program)

**Per-card content, in three possible states:**

*State A — unconfigured* (when the user hasn't entered their initial
test max yet):
- Method name
- Prompt to tap to set up
- Tapping opens Settings

*State B — active* (the normal day-to-day state):
- Method name
- Current position label: `Week 3 · Day 2`
- When they last trained: `Last session: today` / `yesterday` /
  `2 days ago` / `never`
- Rest suggestion: either `ready` (calm, go-ahead feel) or
  `recommended rest` (softer, "maybe come back later" feel — but the
  card is still fully tappable)
- Tapping opens the Session screen

*State C — complete* (after finishing the full 6-week program):
- Method name
- "Program complete"
- Subtle hint that tapping starts a new cycle
- Tapping opens Settings for a re-test

**Key visual decisions for the designer:**
- How to express the two distinct methods — same card layout with
  accent colors? Different iconography? Your call.
- How "ready" vs "recommended rest" is communicated visually without
  feeling like a warning.
- How the `Week X · Day Y` label relates to the method name — is it
  prominent (the thing you read first), or secondary?

### 2. Session

Where the user spends 10–15 minutes doing their workout. Opens when
they tap a method card on Home.

**Content:**
- Screen title showing the method and current milestone:
  `Pushups · Week 3 · Day 2`
- A short list of sets — usually 5 rows, sometimes 6 or 7
  - Each row has: set number, target reps, a checkbox (or equivalent
    "done" affordance)
  - The last set is visually distinguished as "max out" — e.g.
    `Set 5 — max out (target 10+)`
  - A set that was completed with a non-target rep count shows the
    actual number subtly ("actual: 8" under a set with target 10)
- A bottom area with one of two modes:
  - **During the workout** (sets still unchecked): a **Rest Progress
    Bar** — a wide, horizontal, ambient fill that the user triggers by
    tapping "Pause". It fills over 60–120 seconds (varies per set) and
    stays full when done. Tapping again cancels/resets. This is a
    self-service tool, not an enforced timer.
  - **When all sets are ticked**: the bar is replaced by a single
    prominent "Finish session" button. Tapping it commits the session
    and returns to Home, where the card now shows the next position.

**Interactions on each set row:**
- **Tap the checkbox** — marks the set complete with the target rep
  count as the actual. For the max-out set, a small numeric input
  dialog opens to capture the actual count.
- **Long-press the row** — opens the same numeric input dialog,
  allowing the user to record an actual rep count different from the
  target (e.g. "I only did 8 of the 10 target"). Works for any set.

**Key visual decisions for the designer:**
- How to make the checklist feel satisfying but not gamified — this
  isn't a task manager, and there shouldn't be confetti or checkmark
  animations beyond the Material-typical.
- How the max-out row stands apart without feeling like a warning —
  it's the rewarding peak of the session.
- How the rest bar expresses "you're resting" without being a clock —
  it's not a countdown, it's an ambient "am I done resting yet"
  visualization.
- How the swap from rest bar to "Finish session" feels — ideally a
  soft transition, the button appearing like a natural consequence of
  completing the checklist.
- Whether the dialog for entering actual reps should be a centered
  dialog, a bottom sheet, or inline — your call based on ergonomics.

### 3. Settings

A single screen split into two sections, one per method, with
identical controls.

**Per method:**
- Label (`Pushups` / `Pullups`)
- **Initial test max reps** — a number input + Save button. This is
  the "how many can you do cold?" value that determines the
  difficulty level of the prescribed sessions. Editable anytime.
- **Reset progress** — a secondary-styled button. Tapping prompts for
  confirmation (e.g. "Jump pushups back to Week 1 · Day 1. History
  is preserved."). Used when the user finishes the program and
  wants to restart, or when they've drifted off-plan.
- **Advanced** (collapsed by default) — a disclosure toggle. When
  expanded, reveals a "Jump to session index" control (numeric input
  + button). This is an escape hatch: if the user misses sessions or
  does extra ones, they can re-sync manually. Intentionally not
  prominent.

**Key visual decisions for the designer:**
- How much hierarchy the two method sections need — should they feel
  like equal blocks, or should the currently-configured method feel
  more "home" than the unconfigured one?
- How to make "Reset progress" feel safe — it's not destructive (history
  is preserved), but it shouldn't be a tap-through.
- How the Advanced section reveals — inline expand, dialog, second
  screen? Small enough to inline.

### 4. History

A chronological record of every completed session. Opens from Home via
the history icon.

**Content:**
- Title
- Either:
  - Empty state: a calm "No sessions yet" message
  - A list of past sessions, reverse-chronological — the most recent
    session at the top

**Per row:**
- Method + milestone: `Pushups · Week 3 · Day 2`
- Date & time: `Apr 17, 07:12`
- Total reps across all sets: `24 reps total`
- Tappable → opens a detail view

**Detail view** (bottom sheet or similar):
- Method + milestone, date
- Each set listed: target reps vs actual reps
- Total reps at the bottom

**Key visual decisions for the designer:**
- How dense the list feels — a single line per session? Two? With
  ambient date grouping ("This week", "Last week")?
- How the method difference is expressed in the list — same accent
  treatment as the Home cards would carry through nicely.
- How the detail view relates to the list — modal sheet (current),
  full screen, or inline expansion.

---

## Key flows

### Flow 1 — First launch

1. User opens the app for the first time.
2. **Home** shows two cards, both in "unconfigured" state ("Tap to
   set up").
3. User taps the Pushups card → opens Settings.
4. User enters their pushup max (e.g. 8 reps), taps Save.
5. User goes back to Home (system back gesture).
6. The Pushups card is now active: `Week 1 · Day 1`, `Last session:
   never`, `ready`.
7. (Optional) repeats 3–6 for Pullups, or ignores it for now.

### Flow 2 — A typical morning session

1. User opens the app at the park.
2. **Home** shows two active cards. Pushups says `Week 3 · Day 2`,
   `Last session: 2 days ago`, `ready`.
3. User taps the Pushups card → opens Session screen.
4. Sets are listed. User starts doing the workout.
5. After Set 1, user taps the checkbox for Set 1 → ticked with target
   reps recorded.
6. User taps "Pause" at the bottom → the rest progress bar starts
   filling.
7. When rested, user ignores the bar and does Set 2. Taps checkbox →
   done.
8. Sets 3, 4 similarly.
9. Set 5 is the max-out set. User taps its checkbox → a small dialog
   opens asking "how many?". User enters 15, taps Save.
10. All sets ticked. The rest bar is replaced by a "Finish session"
    button.
11. User taps "Finish session" → returned to Home.
12. Pushups card now shows `Week 3 · Day 3`, `Last session: today`,
    `recommended rest`.

### Flow 3 — Overriding a set

1. During a session, user can't finish the target reps for Set 2 (target
   6, only got 5).
2. User long-presses the Set 2 row → dialog opens with "Target: 6" and
   a pre-filled number field.
3. User types `5`, taps Save.
4. Set 2 is now ticked with `actual: 5` shown subtly beneath.
5. Rest of the session continues as normal.

### Flow 4 — Re-test (you feel stronger)

1. User has been away for a while, feels stronger, wants the app to
   prescribe harder sessions.
2. From Home, user taps the settings icon → Settings.
3. User changes the Initial test max under Pushups from `8` to `14`,
   taps Save.
4. Returns to Home. The Pushups card still shows the same position
   (`Week 3 · Day 2`), but the sets inside the next session will now
   be harder — the target reps come from the new difficulty column.

### Flow 5 — Reset after completing the program

1. User finishes the last session of Pushups.
2. Home's Pushups card now shows `Program complete · Tap to reset`.
3. User taps the card → Settings.
4. User taps "Reset progress" → confirmation dialog → Reset.
5. User optionally updates the initial test max to a new, harder
   value.
6. Home's Pushups card is back to `Week 1 · Day 1` — a fresh cycle
   begins.

### Flow 6 — Browse history

1. User is curious about their progress.
2. From Home, user taps the history icon → History screen.
3. List of past sessions, most recent first.
4. User taps a row → detail sheet slides up showing each set's target
   vs actual.
5. User dismisses the sheet → back to the list.

---

## What the designer has latitude on

- **Color palette.** The current placeholder uses stock Material
  indigo. Feel free to propose something warmer, more muted, or more
  distinctive. Only constraint: the "recommended rest" hint should
  feel gentle, not alarming.
- **Typography.** A single expressive typeface paired with a clean
  body is welcome. Readability at arm's length is non-negotiable.
- **Iconography.** Pushup/pullup icons, settings, history — all
  open.
- **Card shapes, motion, spacing.** Play. Keep it light.
- **How the two methods visually differ.** Same shape with accent
  colors? Distinct shapes? Subtle differentiation is probably
  enough — they're both "me at the park," just different muscles.
- **Whether to show a sparkline / tiny progress indicator on each
  card** (e.g. a six-dot progression dots, or a "3 of 18" fraction).
  Optional but could add subtle warmth. Keep it ambient — no charts.

## What the designer shouldn't change

- **Two-card home layout.** Both methods visible at once is the core
  product decision.
- **Checklist-style session screen.** Not a coach flow. Not a rep
  counter. Just a list with checkboxes + an optional rest bar.
- **Passive rest timer.** User-initiated, ambient, not enforced.
- **No enforcement of rest days.** Always a soft hint, never a
  block.
- **No gamification.** No streaks, no badges, no levels, no social.
- **English only, offline only.**

---

## Deliverable

Mockups (static images or interactive) showing each screen in its
normal state plus key variations:

- Home — unconfigured, active, post-session, complete (4 variants)
- Session — fresh (no sets ticked), mid-session (some ticked),
  max-out dialog open, all-done (Finish button visible) (4 variants)
- Settings — default collapsed, advanced expanded (2 variants)
- History — empty, populated list, detail sheet open (3 variants)

Both light and dark mode if scope allows; otherwise whichever you
think represents the design best.
