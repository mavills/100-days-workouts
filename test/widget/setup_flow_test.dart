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
    tempDir = await Directory.systemTemp.createTemp('wt_home_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  Widget buildApp(AppState initial) => ProviderScope(
        overrides: [
          appStateProvider.overrideWith(
            (ref) => AppStateNotifier(initial, directory: tempDir),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      );

  testWidgets('unconfigured home shows both methods as "Tap to set up"',
      (tester) async {
    await tester.pumpWidget(buildApp(AppState.empty()));
    await tester.pumpAndSettle();
    expect(find.text('Pushups'), findsOneWidget);
    expect(find.text('Pullups'), findsOneWidget);
    expect(find.text('Tap to set up'), findsNWidgets(2));
  });

  testWidgets('configured home shows the current milestone', (tester) async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 0),
    );
    await tester.pumpWidget(buildApp(state));
    await tester.pumpAndSettle();
    expect(find.text('Week 1 · Day 1'), findsOneWidget);
    expect(find.textContaining('Last session: never'), findsOneWidget);
  });

  testWidgets('entering a max populates the home card on return', (tester) async {
    await tester.pumpWidget(buildApp(AppState.empty()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pushups'));
    await tester.pumpAndSettle();

    final maxFields = find.widgetWithText(TextField, 'Initial test max reps');
    await tester.enterText(maxFields.first, '8');
    final saveButtons = find.widgetWithText(FilledButton, 'Save');
    await tester.tap(saveButtons.first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Week 1 · Day 1'), findsOneWidget);
  });
}
