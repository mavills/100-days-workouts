import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/app_state_notifier.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/session_screen.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wt_session_test');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  testWidgets('renders session with the right milestone and set targets',
      (tester) async {
    final state = AppState.empty().copyWith(
      pushups: const MethodState(initialTestMax: 8, currentSessionIndex: 0),
    );
    final notifier = AppStateNotifier(state, directory: tempDir);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appStateProvider.overrideWith((ref) => notifier)],
        child: const MaterialApp(
          home: PaperTheme(
            colors: PaperColors.light,
            child: SessionScreen(method: 'pushups'),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('The work.'), findsOneWidget);
    expect(find.text('WEEK 1 · DAY 1'), findsOneWidget);
    expect(find.text('SET 1'), findsOneWidget);
    expect(find.text('SET 5'), findsOneWidget);
    expect(find.text('MAX'), findsOneWidget);
  });
}
