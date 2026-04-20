import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = [...ref.watch(appStateProvider).history]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    final pushupsView = ref.watch(pushupsViewProvider);
    final pullupsView = ref.watch(pullupsViewProvider);
    final pushupsTable = ref.watch(pushupsTableProvider);
    final pullupsTable = ref.watch(pullupsTableProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.isEmpty
          ? const Center(child: Text('No sessions yet'))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, i) {
                final s = history[i];
                final label = _labelFor(
                  method: s.method,
                  scheduleIndex: s.scheduleIndex,
                  pushupsTable: pushupsTable,
                  pullupsTable: pullupsTable,
                  pushupsColumn: pushupsView.column,
                  pullupsColumn: pullupsView.column,
                );
                final date = DateFormat('MMM d, HH:mm').format(s.completedAt);
                return ListTile(
                  title: Text('${_methodLabel(s.method)} · $label'),
                  subtitle: Text('$date · ${s.totalActualReps} reps total'),
                  onTap: () => _showDetail(context, s, label),
                );
              },
            ),
    );
  }

  String _methodLabel(String method) =>
      method == 'pushups' ? 'Pushups' : 'Pullups';

  String _labelFor({
    required String method,
    required int scheduleIndex,
    required List<List<ScheduleSession>> pushupsTable,
    required List<List<ScheduleSession>> pullupsTable,
    required int pushupsColumn,
    required int pullupsColumn,
  }) {
    final table = method == 'pushups' ? pushupsTable : pullupsTable;
    final column = method == 'pushups' ? pushupsColumn : pullupsColumn;
    if (column < table.length && scheduleIndex < table[column].length) {
      return table[column][scheduleIndex].label;
    }
    return 'session ${scheduleIndex + 1}';
  }

  void _showDetail(BuildContext context, LoggedSession s, String label) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_methodLabel(s.method)} · $label',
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
