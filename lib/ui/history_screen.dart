import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/state/providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = [...ref.watch(appStateProvider).history]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.isEmpty
          ? const Center(child: Text('No sessions yet'))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, i) {
                final s = history[i];
                final title =
                    '${_methodLabel(s.method)} · session ${s.scheduleIndex + 1}';
                final date = DateFormat('MMM d, HH:mm').format(s.completedAt);
                return ListTile(
                  title: Text(title),
                  subtitle: Text('$date · ${s.totalActualReps} reps total'),
                  onTap: () => _showDetail(context, s),
                );
              },
            ),
    );
  }

  String _methodLabel(String method) =>
      method == 'pushups' ? 'Pushups' : 'Pullups';

  void _showDetail(BuildContext context, LoggedSession s) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_methodLabel(s.method)} · session ${s.scheduleIndex + 1}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < s.sets.length; i++)
              Text(
                'Set ${i + 1}: target ${s.sets[i].targetReps}, actual ${s.sets[i].actualReps}',
              ),
            const SizedBox(height: 12),
            Text('Total reps: ${s.totalActualReps}'),
          ],
        ),
      ),
    );
  }
}
