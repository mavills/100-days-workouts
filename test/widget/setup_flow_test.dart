import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/home_screen.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';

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
        child: const MaterialApp(
          home: PaperTheme(
            colors: PaperColors.light,
            child: HomeScreen(),
          ),
        ),
      );

  testWidgets('unconfigured home shows begin-here copy for both methods',
      (tester) async {
    await tester.pumpWidget(buildApp(AppState.empty()));
    await tester.pumpAndSettle();
    expect(find.text('— PUSHUPS'), findsOneWidget);
    expect(find.text('— PULLUPS'), findsOneWidget);
    expect(find.text('Begin here'), findsNWidgets(2));
  });

  testWidgets('configured home shows Week/Day milestone', (tester) async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 0),
    );
    await tester.pumpWidget(buildApp(state));
    await tester.pumpAndSettle();
    expect(find.text('Week 1'), findsOneWidget);
    expect(find.text('· Day 1'), findsOneWidget);
  });
}
