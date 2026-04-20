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
