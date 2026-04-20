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

  test('retest at a later stage re-buckets using that stage\'s boundaries',
      () async {
    // Stage 1 = sessions 6..11 (weeks 3-4). Its brackets split at 21 and 26.
    final state = AppState.empty().copyWith(
      pushups: const MethodState(
        initialTestMax: 8,
        tier: 1,
        currentSessionIndex: 6,
      ),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);
    await notifier.setInitialTestMax('pushups', 23);
    expect(notifier.state.pushups.initialTestMax, 23);
    // 21 <= 23 < 26 in stage-1 brackets → tier 1.
    expect(notifier.state.pushups.tier, 1);
    // A score of 30 at the same stage would put the user in tier 2.
    await notifier.setInitialTestMax('pushups', 30);
    expect(notifier.state.pushups.tier, 2);
  });

  test('pullups retest that changes tier resets index and clears completedAt',
      () async {
    // User finished the 6-8 bucket (tier 0) and now retests at 12.
    final state = AppState.empty().copyWith(
      pullups: MethodState(
        initialTestMax: 8,
        tier: 0,
        tierRecordedAtSession: 0,
        currentSessionIndex: 6,
        completedAt: DateTime(2026, 4, 15),
      ),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);
    await notifier.setInitialTestMax('pullups', 12);
    // 12 falls in the 12-15 bucket (tier 2 with pullupsBoundaries = [9, 12, ...]).
    expect(notifier.state.pullups.tier, 2);
    expect(notifier.state.pullups.currentSessionIndex, 0);
    expect(notifier.state.pullups.completedAt, isNull);
  });

  test('acknowledgeStage records the current session without changing tier',
      () async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(
        initialTestMax: 8,
        tier: 1,
        tierRecordedAtSession: 0,
        currentSessionIndex: 7,
      ),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);
    await notifier.acknowledgeStage('pushups');
    expect(notifier.state.pushups.tier, 1);
    expect(notifier.state.pushups.tierRecordedAtSession, 7);
  });

  test('setInitialTestMax keeps currentSessionIndex when already started',
      () async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 5, currentSessionIndex: 4),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);
    await notifier.setInitialTestMax('pushups', 10);
    expect(notifier.state.pushups.currentSessionIndex, 4);
    expect(notifier.state.pushups.initialTestMax, 10);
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

    await notifier.finishSession(
      LoggedSession(
        method: 'pushups',
        scheduleIndex: 17,
        startedAt: DateTime.now(),
        completedAt: DateTime.now(),
        sets: const [LoggedSet(targetReps: 10, actualReps: 10)],
      ),
      scheduleLengthForMethod: 18,
    );

    expect(notifier.state.pushups.currentSessionIndex, 18);
    expect(notifier.state.pushups.completedAt, isNotNull);
  });

  test('resetProgress zeros index and clears completedAt, keeps history',
      () async {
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
