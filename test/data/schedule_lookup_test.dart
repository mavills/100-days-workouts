import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/schedule.dart';

void main() {
  const boundaries = [6, 11, 21];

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
