import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';

void main() {
  test('AppState round-trips through JSON', () {
    final original = AppState(
      version: 1,
      pushups: const MethodState(initialTestMax: 12, currentSessionIndex: 3),
      pullups: const MethodState(initialTestMax: null, currentSessionIndex: -1),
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
