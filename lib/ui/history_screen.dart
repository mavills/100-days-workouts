import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/theme/paper_background.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    final history = [...ref.watch(appStateProvider).history]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    final pushupsView = ref.watch(pushupsViewProvider);
    final pullupsView = ref.watch(pullupsViewProvider);
    final pushupsTable = ref.watch(pushupsTableProvider);
    final pullupsTable = ref.watch(pullupsTableProvider);

    return Scaffold(
      backgroundColor: c.paper,
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 6),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chevron_left,
                                size: 18, color: c.inkSoft),
                            const SizedBox(width: 2),
                            Text(
                              'BACK',
                              style: mono(context,
                                  size: 11,
                                  letterSpacing: 2.0,
                                  color: c.inkSoft),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '— HISTORY',
                      style: mono(context,
                          size: 11, letterSpacing: 2.4, color: c.inkFaint),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      history.isEmpty ? 'Nothing yet.' : 'What you did.',
                      style: body(context,
                          size: 34,
                          weight: FontWeight.w500,
                          letterSpacing: -0.85,
                          height: 1.08,
                          style: FontStyle.italic,
                          color: c.ink),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: history.isEmpty
                    ? const SizedBox.shrink()
                    : ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: history.length,
                        itemBuilder: (context, i) {
                          final s = history[i];
                          final label = _scheduleLabel(
                            method: s.method,
                            scheduleIndex: s.scheduleIndex,
                            pushupsTable: pushupsTable,
                            pullupsTable: pullupsTable,
                            pushupsColumn: pushupsView.column,
                            pullupsColumn: pullupsView.column,
                          );
                          return _HistoryRow(
                            session: s,
                            label: label,
                            onTap: () => _openDetail(context, s, label),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _scheduleLabel({
    required String method,
    required int scheduleIndex,
    required List<List<ScheduleSession>> pushupsTable,
    required List<List<ScheduleSession>> pullupsTable,
    required int pushupsColumn,
    required int pullupsColumn,
  }) {
    final table = method == 'pushups' ? pushupsTable : pullupsTable;
    final col = method == 'pushups' ? pushupsColumn : pullupsColumn;
    if (col < table.length && scheduleIndex < table[col].length) {
      return table[col][scheduleIndex].label;
    }
    return 'Session ${scheduleIndex + 1}';
  }

  void _openDetail(BuildContext context, LoggedSession s, String label) {
    final c = PaperTheme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.paperDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '— ${s.method.toUpperCase()}',
                style: mono(context,
                    size: 11, letterSpacing: 2.4, color: c.inkFaint),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: body(context,
                    size: 26,
                    weight: FontWeight.w500,
                    letterSpacing: -0.6,
                    style: FontStyle.italic,
                    color: c.ink),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < s.sets.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text(
                          'SET ${i + 1}',
                          style: mono(context,
                              size: 10,
                              letterSpacing: 1.8,
                              color: c.inkFaint),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'goal ${s.sets[i].targetReps}',
                          style: mono(context,
                              size: 12,
                              letterSpacing: 0.2,
                              color: c.inkFaint),
                        ),
                      ),
                      Text(
                        '${s.sets[i].actualReps}',
                        style: body(context,
                            size: 22,
                            weight: FontWeight.w500,
                            color: s.sets[i].actualReps == s.sets[i].targetReps
                                ? c.ink
                                : c.stamp),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Container(height: 1, color: c.paperEdge),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'TOTAL',
                    style: mono(context,
                        size: 10, letterSpacing: 2.0, color: c.inkFaint),
                  ),
                  const Spacer(),
                  Text(
                    '${s.totalActualReps} reps',
                    style: body(context,
                        size: 18, weight: FontWeight.w500, color: c.ink),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final LoggedSession session;
  final String label;
  final VoidCallback onTap;

  const _HistoryRow({
    required this.session,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    final date = DateFormat('MMM d · HH:mm').format(session.completedAt);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.paperEdge, width: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        session.method == 'pushups' ? 'PUSHUPS' : 'PULLUPS',
                        style: mono(context,
                            size: 10,
                            letterSpacing: 2.2,
                            color: c.inkFaint),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        date,
                        style: mono(context,
                            size: 10, letterSpacing: 1.4, color: c.inkFaint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: body(context,
                        size: 20,
                        weight: FontWeight.w500,
                        letterSpacing: -0.3,
                        color: c.ink),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${session.totalActualReps}',
                  style: body(context,
                      size: 28,
                      weight: FontWeight.w500,
                      letterSpacing: -0.8,
                      color: c.ink),
                ),
                Text(
                  'REPS',
                  style: mono(context,
                      size: 9, letterSpacing: 1.8, color: c.inkFaint),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
