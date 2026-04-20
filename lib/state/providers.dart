import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/data/pullups_schedule.dart';
import 'package:workout_tracker/data/pushups_schedule.dart';
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/persistence.dart';

final appStateProvider =
    StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier(AppState.empty());
});

final pushupsTableProvider = Provider<List<List<ScheduleSession>>>(
  (ref) => pushupsSchedule,
);
final pullupsTableProvider = Provider<List<List<ScheduleSession>>>(
  (ref) => pullupsSchedule,
);

final pushupsBoundariesProvider =
    Provider<List<int>>((ref) => pushupsBoundaries);
final pullupsBoundariesProvider =
    Provider<List<int>>((ref) => pullupsBoundaries);

class MethodView {
  final int? testMax;
  final int currentIndex;
  final int column;
  final int scheduleLength;
  final bool isComplete;
  final ScheduleSession? currentSession;
  final DateTime? lastCompletedAt;
  // Pushups-only: true when the user has moved into a new stage without
  // recording a retest there. Always false for pullups (single-bucket model).
  final bool needsRetestNudge;
  // Label for the nudge, e.g. "WEEK 3 BEGINS". Null when no nudge applies.
  final String? upcomingStageLabel;

  const MethodView({
    required this.testMax,
    required this.currentIndex,
    required this.column,
    required this.scheduleLength,
    required this.isComplete,
    required this.currentSession,
    required this.lastCompletedAt,
    this.needsRetestNudge = false,
    this.upcomingStageLabel,
  });
}

MethodView _buildMethodView({
  required MethodState methodState,
  required String method,
  required List<List<ScheduleSession>> table,
  required List<int> boundaries,
  required List<LoggedSession> history,
}) {
  if (methodState.initialTestMax == null) {
    return const MethodView(
      testMax: null,
      currentIndex: -1,
      column: 0,
      scheduleLength: 0,
      isComplete: false,
      currentSession: null,
      lastCompletedAt: null,
    );
  }
  // Prefer the explicit tier if the user has it (set at setup or retest).
  // Fall back to deriving from the initial test max for legacy saved state.
  final col = methodState.tier ??
      columnFor(methodState.initialTestMax!, boundaries);
  final len = scheduleLength(table: table, column: col);
  final idx = methodState.currentSessionIndex;
  final complete = idx >= len;
  final session = (idx >= 0 && !complete)
      ? sessionAt(table: table, column: col, index: idx)
      : null;
  final last = history
      .where((s) => s.method == method)
      .fold<DateTime?>(
        null,
        (acc, s) =>
            acc == null || s.completedAt.isAfter(acc) ? s.completedAt : acc,
      );

  // Pushups-only stage tracking: nudge when the current session sits in a
  // later stage than the one at which the tier was last recorded.
  var needsNudge = false;
  String? stageLabel;
  if (method == 'pushups' && !complete && idx >= 0) {
    final currentStage = pushupsStageFor(idx);
    final recordedStage =
        pushupsStageFor(methodState.tierRecordedAtSession ?? 0);
    if (currentStage > recordedStage) {
      needsNudge = true;
      stageLabel = 'WEEK ${pushupsStageStartWeek(currentStage)} BEGINS';
    }
  }

  return MethodView(
    testMax: methodState.initialTestMax,
    currentIndex: idx,
    column: col,
    scheduleLength: len,
    isComplete: complete,
    currentSession: session,
    lastCompletedAt: last,
    needsRetestNudge: needsNudge,
    upcomingStageLabel: stageLabel,
  );
}

final pushupsViewProvider = Provider<MethodView>((ref) {
  final state = ref.watch(appStateProvider);
  return _buildMethodView(
    methodState: state.pushups,
    method: 'pushups',
    table: ref.watch(pushupsTableProvider),
    boundaries: ref.watch(pushupsBoundariesProvider),
    history: state.history,
  );
});

final pullupsViewProvider = Provider<MethodView>((ref) {
  final state = ref.watch(appStateProvider);
  return _buildMethodView(
    methodState: state.pullups,
    method: 'pullups',
    table: ref.watch(pullupsTableProvider),
    boundaries: ref.watch(pullupsBoundariesProvider),
    history: state.history,
  );
});

Future<Override> loadAppStateOverride() async {
  final loaded = await loadAppState();
  return appStateProvider.overrideWith((ref) => AppStateNotifier(loaded));
}
