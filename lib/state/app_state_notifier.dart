import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/persistence.dart';

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier(super.initial, {Directory? directory}) : _directory = directory;

  final Directory? _directory;

  Future<void> _persist() => saveAppState(state, directory: _directory);

  Future<void> setInitialTestMax(String method, int max) async {
    state = _mutateMethod(
      method,
      (m) => m.copyWith(
        initialTestMax: max,
        currentSessionIndex: m.currentSessionIndex < 0 ? 0 : m.currentSessionIndex,
      ),
    );
    await _persist();
  }

  Future<void> setCurrentSessionIndex(String method, int index) async {
    state = _mutateMethod(method, (m) => m.copyWith(currentSessionIndex: index));
    await _persist();
  }

  Future<void> finishSession(
    LoggedSession logged, {
    int? scheduleLengthForMethod,
  }) async {
    final newHistory = [...state.history, logged];
    state = state.copyWith(history: newHistory);
    state = _mutateMethod(logged.method, (m) {
      final nextIndex = m.currentSessionIndex + 1;
      final justFinished = scheduleLengthForMethod != null &&
          nextIndex >= scheduleLengthForMethod;
      return m.copyWith(
        currentSessionIndex: nextIndex,
        completedAt: justFinished ? DateTime.now() : m.completedAt,
      );
    });
    await _persist();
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
