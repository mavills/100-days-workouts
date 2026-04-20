import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/history_screen.dart';
import 'package:workout_tracker/ui/session_screen.dart';
import 'package:workout_tracker/ui/settings_screen.dart';
import 'package:workout_tracker/ui/widgets/method_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pushups = ref.watch(pushupsViewProvider);
    final pullups = ref.watch(pullupsViewProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MethodCard(
            title: 'Pushups',
            view: pushups,
            onTap: pushups.currentSession == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SessionScreen(method: 'pushups'),
                    )),
            onSetupTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(height: 16),
          MethodCard(
            title: 'Pullups',
            view: pullups,
            onTap: pullups.currentSession == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SessionScreen(method: 'pullups'),
                    )),
            onSetupTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
