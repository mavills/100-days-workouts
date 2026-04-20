import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/data/pullups_schedule.dart';
import 'package:workout_tracker/data/pushups_schedule.dart';
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/persistence.dart';

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier(super.initial, {Directory? directory}) : _directory = directory;

  final Directory? _directory;

  Future<void> _persist() => saveAppState(state, directory: _directory);

  Future<void> setInitialTestMax(String method, int max) async {
    state = _mutateMethod(
      method,
      (m) {
        final sessionIndex =
            m.currentSessionIndex < 0 ? 0 : m.currentSessionIndex;
        final newTier = _tierFor(method, max, sessionIndex);
        // On a pullups bucket change, jump to the start of the new bucket and
        // drop any "complete" flag — the old bucket's length doesn't apply.
        final tierChanged = m.tier != null && m.tier != newTier;
        final resetPosition = method == 'pullups' && tierChanged;
        return m.copyWith(
          initialTestMax: max,
          tier: newTier,
          tierRecordedAtSession: resetPosition ? 0 : sessionIndex,
          currentSessionIndex: resetPosition ? 0 : sessionIndex,
          completedAt: resetPosition ? null : m.completedAt,
        );
      },
    );
    await _persist();
  }

  // Records that the user has accepted their current tier for the stage their
  // current session sits in, without entering a new number. Used to dismiss
  // the retest nudge at a stage boundary.
  Future<void> acknowledgeStage(String method) async {
    state = _mutateMethod(
      method,
      (m) => m.copyWith(tierRecordedAtSession: m.currentSessionIndex),
    );
    await _persist();
  }

  // Pick the right bucket boundaries for this method and current session.
  // For pushups the boundaries change per stage (weeks 1-2, 3-4, 5, 6);
  // for pullups one set of boundaries covers all buckets.
  int _tierFor(String method, int max, int sessionIndex) {
    switch (method) {
      case 'pushups':
        final stage = pushupsStageFor(sessionIndex);
        return columnFor(max, pushupsStageBoundaries[stage]);
      case 'pullups':
        return columnFor(max, pullupsBoundaries);
      default:
        throw ArgumentError('Unknown method: $method');
    }
  }

  Future<void> setCurrentSessionIndex(String method, int index) async {
    state = _mutateMethod(method, (m) => m.copyWith(currentSessionIndex: index));
    await _persist();
  }

  Future<void> finishSession(
    LoggedSession logged, {
    int? scheduleLengthForMethod,
  }) async {
    final current = _methodFor(logged.method);
    final nextIndex = current.currentSessionIndex + 1;
    final justFinished = scheduleLengthForMethod != null &&
        nextIndex >= scheduleLengthForMethod;
    final updated = current.copyWith(
      currentSessionIndex: nextIndex,
      completedAt: justFinished ? DateTime.now() : current.completedAt,
    );
    state = state.copyWith(
      history: [...state.history, logged],
      pushups: logged.method == 'pushups' ? updated : state.pushups,
      pullups: logged.method == 'pullups' ? updated : state.pullups,
    );
    await _persist();
  }

  MethodState _methodFor(String method) {
    switch (method) {
      case 'pushups':
        return state.pushups;
      case 'pullups':
        return state.pullups;
      default:
        throw ArgumentError('Unknown method: $method');
    }
  }

  Future<void> resetProgress(String method) async {
    state = _mutateMethod(
      method,
      (m) => m.copyWith(currentSessionIndex: 0, completedAt: null),
    );
    await _persist();
  }

  AppState _mutateMethod(String method, MethodState Function(MethodState) fn) {
    switch (method) {
      case 'pushups':
        return state.copyWith(pushups: fn(state.pushups));
      case 'pullups':
        return state.copyWith(pullups: fn(state.pullups));
      default:
        throw ArgumentError('Unknown method: $method');
    }
  }
}
