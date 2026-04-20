import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/home_screen.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wt_session_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  testWidgets('completing all sets and tapping finish advances the index',
      (tester) async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 0),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appStateProvider.overrideWith((ref) => notifier)],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pushups'));
    await tester.pumpAndSettle();

    final checkboxes = find.byType(Checkbox);
    final count = tester.widgetList(checkboxes).length;
    for (var i = 0; i < count - 1; i++) {
      await tester.tap(checkboxes.at(i));
      await tester.pumpAndSettle();
    }

    await tester.tap(checkboxes.at(count - 1));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Finish session'));
    await tester.pumpAndSettle();

    expect(notifier.state.pushups.currentSessionIndex, 1);
    expect(notifier.state.history, hasLength(1));
  });
}
