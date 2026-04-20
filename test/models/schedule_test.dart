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
