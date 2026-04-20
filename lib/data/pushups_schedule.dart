import 'package:workout_tracker/models/schedule.dart';

// Data transcribed from hundredpushups.com (weeks 1-6).
// The site re-tests the user after weeks 2, 4, and 5 and may rebucket them
// into a different column for the next stage. The app stores the user's
// current tier (0..2) rather than their raw test number; when a retest is
// entered, the tier is derived using the brackets that apply to the stage
// the user is currently in.

// Bracket for stage 0 (initial test); kept for backward compat with older
// saved state that only has initialTestMax.
const pushupsBoundaries = [6, 11];

// One entry per stage (weeks 1-2, 3-4, 5, 6). Each is the boundaries list
// passed to columnFor() to turn a raw rep count into a tier index 0..2.
const List<List<int>> pushupsStageBoundaries = [
  [6, 11],    // stage 0: weeks 1-2 — columns <5 / 6-10 / 11-20
  [21, 26],   // stage 1: weeks 3-4 — columns 16-20 / 21-25 / >25
  [36, 41],   // stage 2: week 5    — columns 31-35 / 36-40 / >40
  [51, 61],   // stage 3: week 6    — columns 46-50 / 51-60 / >60
];

// Maps a flat session index (0..17) to its stage (0..3).
int pushupsStageFor(int sessionIndex) {
  if (sessionIndex < 6) return 0;    // weeks 1-2 → 6 sessions
  if (sessionIndex < 12) return 1;   // weeks 3-4 → 6 more
  if (sessionIndex < 15) return 2;   // week 5    → 3 more
  return 3;                          // week 6    → final 3
}

// The calendar week a stage starts at — used in nudge copy ("WEEK 3 BEGINS").
int pushupsStageStartWeek(int stage) {
  switch (stage) {
    case 0:
      return 1;
    case 1:
      return 3;
    case 2:
      return 5;
    case 3:
      return 6;
    default:
      return 1;
  }
}

final List<List<ScheduleSession>> pushupsSchedule = [
  [
    const ScheduleSession(week: 1, day: 1, sets: [
      SetSpec(targetReps: 2, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 3, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 2, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 2, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 3, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 1, day: 2, sets: [
      SetSpec(targetReps: 3, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 2, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 3, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 1, day: 3, sets: [
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 5, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 5, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 2, day: 1, sets: [
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 6, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 2, day: 2, sets: [
      SetSpec(targetReps: 5, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 7, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 2, day: 3, sets: [
      SetSpec(targetReps: 5, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 7, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 5, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 5, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 8, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 3, day: 1, sets: [
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 7, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 7, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 9, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 3, day: 2, sets: [
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 12, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 3, day: 3, sets: [
      SetSpec(targetReps: 11, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 13, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 4, day: 1, sets: [
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 11, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 16, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 4, day: 2, sets: [
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 18, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 4, day: 3, sets: [
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 20, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 5, day: 1, sets: [
      SetSpec(targetReps: 17, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 19, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 20, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 5, day: 2, sets: [
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 25, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 5, day: 3, sets: [
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 30, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 6, day: 1, sets: [
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 40, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 6, day: 2, sets: [
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 44, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 6, day: 3, sets: [
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 17, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 17, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 50, isMaxOut: true, restSeconds: 45),
    ]),
  ],
  [
    const ScheduleSession(week: 1, day: 1, sets: [
      SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 4, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 5, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 1, day: 2, sets: [
      SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 6, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 7, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 1, day: 3, sets: [
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 7, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 7, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 10, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 2, day: 1, sets: [
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 11, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 11, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 2, day: 2, sets: [
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 13, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 2, day: 3, sets: [
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 15, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 3, day: 1, sets: [
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 17, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 13, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 17, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 3, day: 2, sets: [
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 19, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 19, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 3, day: 3, sets: [
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 21, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 21, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 4, day: 1, sets: [
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 25, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 4, day: 2, sets: [
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 28, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 4, day: 3, sets: [
      SetSpec(targetReps: 23, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 28, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 23, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 23, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 33, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 5, day: 1, sets: [
      SetSpec(targetReps: 28, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 35, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 35, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 5, day: 2, sets: [
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 40, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 5, day: 3, sets: [
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 17, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 17, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 45, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 6, day: 1, sets: [
      SetSpec(targetReps: 40, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 50, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 50, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 6, day: 2, sets: [
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 23, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 23, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 53, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 6, day: 3, sets: [
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 55, isMaxOut: true, restSeconds: 45),
    ]),
  ],
  [
    const ScheduleSession(week: 1, day: 1, sets: [
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 7, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 7, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 9, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 1, day: 2, sets: [
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 8, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 12, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 1, day: 3, sets: [
      SetSpec(targetReps: 11, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 9, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 13, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 2, day: 1, sets: [
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 10, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 15, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 2, day: 2, sets: [
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 12, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 17, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 2, day: 3, sets: [
      SetSpec(targetReps: 16, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 17, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 20, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 3, day: 1, sets: [
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 14, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 20, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 3, day: 2, sets: [
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 15, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 25, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 3, day: 3, sets: [
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 28, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 4, day: 1, sets: [
      SetSpec(targetReps: 21, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 21, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 21, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 32, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 4, day: 2, sets: [
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 29, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 25, isMaxOut: false, restSeconds: 90),
      SetSpec(targetReps: 36, isMaxOut: true, restSeconds: 90),
    ]),
    const ScheduleSession(week: 4, day: 3, sets: [
      SetSpec(targetReps: 29, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 33, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 29, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 29, isMaxOut: false, restSeconds: 120),
      SetSpec(targetReps: 40, isMaxOut: true, restSeconds: 120),
    ]),
    const ScheduleSession(week: 5, day: 1, sets: [
      SetSpec(targetReps: 36, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 40, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 24, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 40, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 5, day: 2, sets: [
      SetSpec(targetReps: 19, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 19, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 45, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 5, day: 3, sets: [
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 24, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 24, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 20, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 50, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 6, day: 1, sets: [
      SetSpec(targetReps: 45, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 55, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 35, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 60),
      SetSpec(targetReps: 55, isMaxOut: true, restSeconds: 60),
    ]),
    const ScheduleSession(week: 6, day: 2, sets: [
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 30, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 24, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 24, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 18, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 58, isMaxOut: true, restSeconds: 45),
    ]),
    const ScheduleSession(week: 6, day: 3, sets: [
      SetSpec(targetReps: 26, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 26, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 33, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 33, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 26, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 26, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 22, isMaxOut: false, restSeconds: 45),
      SetSpec(targetReps: 60, isMaxOut: true, restSeconds: 45),
    ]),
  ],
];
