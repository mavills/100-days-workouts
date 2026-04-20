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
