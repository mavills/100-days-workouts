import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/widgets/actual_reps_dialog.dart';
import 'package:workout_tracker/ui/widgets/rest_progress_bar.dart';

class SessionScreen extends ConsumerStatefulWidget {
  final String method;
  const SessionScreen({super.key, required this.method});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final Map<int, int> _actualReps = {};
  late final DateTime _startedAt = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final view = widget.method == 'pushups'
        ? ref.watch(pushupsViewProvider)
        : ref.watch(pullupsViewProvider);
    final session = view.currentSession;
    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Session')),
        body: const Center(child: Text('No session — go set up in Settings.')),
      );
    }

    final title = widget.method == 'pushups' ? 'Pushups' : 'Pullups';
    final firstIncomplete = _firstIncompleteIndex(session.sets.length);
    final restSeconds = firstIncomplete == null
        ? session.sets.last.restSeconds
        : session.sets[firstIncomplete].restSeconds;
    final allDone = _allSetsDone(session.sets.length);

    return Scaffold(
      appBar: AppBar(title: Text('$title · ${session.label}')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: session.sets.length,
              itemBuilder: (context, i) {
                final set = session.sets[i];
                final done = _actualReps.containsKey(i);
                final actual = _actualReps[i];

                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: done,
                      onChanged: (_) =>
                          _toggleSet(i, set.targetReps, set.isMaxOut),
                    ),
                    title: Text(
                      set.isMaxOut
                          ? 'Set ${i + 1} — max out (target ${set.targetReps}+)'
                          : 'Set ${i + 1} — target ${set.targetReps} reps',
                    ),
                    subtitle: done && actual != set.targetReps
                        ? Text('actual: $actual')
                        : null,
                    onLongPress: () =>
                        _editActual(i, set.targetReps, set.isMaxOut),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: allDone
                ? SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _finish(session),
                      child: const Text('Finish session'),
                    ),
                  )
                : RestProgressBar(
                    key: ValueKey(restSeconds),
                    durationSeconds: restSeconds,
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleSet(int index, int target, bool isMaxOut) async {
    if (_actualReps.containsKey(index)) {
      setState(() => _actualReps.remove(index));
      return;
    }
    if (isMaxOut) {
      final entered = await showActualRepsDialog(
        context,
        target: target,
        isMaxOut: true,
      );
      if (entered == null) return;
      setState(() => _actualReps[index] = entered);
      return;
    }
    setState(() => _actualReps[index] = target);
  }

  Future<void> _editActual(int index, int target, bool isMaxOut) async {
    final entered = await showActualRepsDialog(
      context,
      target: target,
      isMaxOut: isMaxOut,
      current: _actualReps[index],
    );
    if (entered == null) return;
    setState(() => _actualReps[index] = entered);
  }

  int? _firstIncompleteIndex(int total) {
    for (var i = 0; i < total; i++) {
      if (!_actualReps.containsKey(i)) return i;
    }
    return null;
  }

  bool _allSetsDone(int total) => _actualReps.length == total;

  Future<void> _finish(ScheduleSession session) async {
    final view = widget.method == 'pushups'
        ? ref.read(pushupsViewProvider)
        : ref.read(pullupsViewProvider);
    final table = widget.method == 'pushups'
        ? ref.read(pushupsTableProvider)
        : ref.read(pullupsTableProvider);

    final logged = LoggedSession(
      method: widget.method,
      scheduleIndex: view.currentIndex,
      startedAt: _startedAt,
      completedAt: DateTime.now(),
      sets: [
        for (var i = 0; i < session.sets.length; i++)
          LoggedSet(
            targetReps: session.sets[i].targetReps,
            actualReps: _actualReps[i] ?? session.sets[i].targetReps,
          ),
      ],
    );

    await ref.read(appStateProvider.notifier).finishSession(
          logged,
          scheduleLengthForMethod:
              scheduleLength(table: table, column: view.column),
        );
    if (mounted) Navigator.of(context).pop();
  }
}
