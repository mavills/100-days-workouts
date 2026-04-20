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
