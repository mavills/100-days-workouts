import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/persistence.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wt_persist_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('loadAppState returns empty state when file missing', () async {
    final state = await loadAppState(directory: tempDir);
    expect(state.history, isEmpty);
    expect(state.pushups.initialTestMax, isNull);
  });

  test('saveAppState writes JSON that loadAppState can read back', () async {
    final original = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 2),
    );
    await saveAppState(original, directory: tempDir);
    final roundTripped = await loadAppState(directory: tempDir);
    expect(roundTripped.pushups.initialTestMax, 8);
    expect(roundTripped.pushups.currentSessionIndex, 2);
  });

  test('saveAppState leaves no temp file behind', () async {
    final first = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 5, currentSessionIndex: 0),
    );
    await saveAppState(first, directory: tempDir);

    final second = first.copyWith(
      pushups: const MethodState(initialTestMax: 10, currentSessionIndex: 3),
    );
    await saveAppState(second, directory: tempDir);

    final entries = tempDir.listSync().map((e) => e.path.split('/').last).toList();
    expect(entries, ['app_state.json']);

    final loaded = await loadAppState(directory: tempDir);
    expect(loaded.pushups.initialTestMax, 10);
  });
}
