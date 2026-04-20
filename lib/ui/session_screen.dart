import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/data/schedule_lookup.dart';
import 'package:workout_tracker/models/app_state.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/theme/paper_background.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';
import 'package:workout_tracker/ui/widgets/ink_tick.dart';

class SessionScreen extends ConsumerStatefulWidget {
  final String method;
  const SessionScreen({super.key, required this.method});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final Map<int, int> _logged = {};
  int? _editingIndex;
  _Rest? _rest;
  late final DateTime _startedAt = DateTime.now();
  bool _finishing = false;

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    final view = widget.method == 'pushups'
        ? ref.watch(pushupsViewProvider)
        : ref.watch(pullupsViewProvider);
    final session = view.currentSession;
    final title = widget.method == 'pushups' ? 'Pushups' : 'Pullups';

    if (session == null) {
      return Scaffold(
        backgroundColor: c.paper,
        body: PaperBackground(
          child: SafeArea(
            child: Center(
              child: Text(
                'No session — open Settings.',
                style: body(context, color: c.inkSoft),
              ),
            ),
          ),
        ),
      );
    }

    final allDone = _logged.length == session.sets.length;

    return Scaffold(
      backgroundColor: c.paper,
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
            children: [
              _Header(
                week: session.week,
                day: session.day,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 22),
              Text(
                '— ${title.toUpperCase()}',
                style: mono(context,
                    size: 11, letterSpacing: 2.4, color: c.inkFaint),
              ),
              const SizedBox(height: 8),
              Text(
                allDone ? 'Nicely done.' : 'The work.',
                style: body(context,
                    size: 34,
                    weight: FontWeight.w500,
                    letterSpacing: -0.85,
                    height: 1.08,
                    style: FontStyle.italic,
                    color: c.ink),
              ),
              const SizedBox(height: 28),
              Container(height: 1, color: c.paperEdge),
              for (var i = 0; i < session.sets.length; i++)
                _SetRow(
                  index: i,
                  set: session.sets[i],
                  isLast: i == session.sets.length - 1,
                  logged: _logged[i],
                  editing: _editingIndex == i,
                  rest: _rest != null && _rest!.index == i ? _rest : null,
                  onTap: () => _toggleSet(i, session.sets[i]),
                  onLongPress: () => setState(() => _editingIndex = i),
                  onEditChanged: (n) => setState(() {
                    _logged[i] = n;
                  }),
                  onEditConfirm: (n) => _confirmEdit(i, session.sets[i], n),
                  onEditCancel: () => setState(() {
                    _editingIndex = null;
                    if (_logged[i] == null) _logged.remove(i);
                  }),
                  onRestDone: () => setState(() => _rest = null),
                  onRestSkip: () => setState(() => _rest = null),
                ),
              const SizedBox(height: 22),
              _Footer(
                restSeconds: _firstIncompleteRest(session),
                doneCount: _logged.length,
                total: session.sets.length,
                allDone: allDone,
                finishing: _finishing,
                onFinish: () => _finish(session, view, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _firstIncompleteRest(ScheduleSession session) {
    for (var i = 0; i < session.sets.length; i++) {
      if (!_logged.containsKey(i)) return session.sets[i].restSeconds;
    }
    return session.sets.last.restSeconds;
  }

  void _toggleSet(int index, SetSpec set) {
    if (_editingIndex != null) {
      setState(() => _editingIndex = null);
      return;
    }
    if (_logged.containsKey(index)) {
      setState(() {
        _logged.remove(index);
        if (_rest != null && _rest!.index == index) _rest = null;
      });
      return;
    }
    if (set.isMaxOut) {
      setState(() {
        _editingIndex = index;
        _logged[index] = set.targetReps;
      });
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _logged[index] = set.targetReps;
      if (index < _sessionLength() - 1) {
        _rest = _Rest(
          index: index,
          startedAt: DateTime.now(),
          durationSeconds: set.restSeconds,
        );
      }
    });
  }

  int _sessionLength() {
    final view = widget.method == 'pushups'
        ? ref.read(pushupsViewProvider)
        : ref.read(pullupsViewProvider);
    return view.currentSession?.sets.length ?? 0;
  }

  void _confirmEdit(int index, SetSpec set, int value) {
    HapticFeedback.lightImpact();
    setState(() {
      _logged[index] = value;
      _editingIndex = null;
      if (index < _sessionLength() - 1) {
        _rest = _Rest(
          index: index,
          startedAt: DateTime.now(),
          durationSeconds: set.restSeconds,
        );
      } else {
        _rest = null;
      }
    });
  }

  Future<void> _finish(
      ScheduleSession session, MethodView view, WidgetRef ref) async {
    if (_finishing) return;
    setState(() => _finishing = true);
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
            actualReps: _logged[i] ?? session.sets[i].targetReps,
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

class _Rest {
  final int index;
  final DateTime startedAt;
  final int durationSeconds;
  _Rest({
    required this.index,
    required this.startedAt,
    required this.durationSeconds,
  });
}

class _Header extends StatelessWidget {
  final int week;
  final int day;
  final VoidCallback onBack;

  const _Header({required this.week, required this.day, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          InkWell(
            onTap: onBack,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chevron_left, size: 18, color: c.inkSoft),
                  const SizedBox(width: 2),
                  Text(
                    'BACK',
                    style: mono(context,
                        size: 11, letterSpacing: 2.0, color: c.inkSoft),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            'WEEK $week · DAY $day',
            style: mono(context,
                size: 10, letterSpacing: 2.2, color: c.inkFaint),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final int restSeconds;
  final int doneCount;
  final int total;
  final bool allDone;
  final bool finishing;
  final VoidCallback onFinish;

  const _Footer({
    required this.restSeconds,
    required this.doneCount,
    required this.total,
    required this.allDone,
    required this.finishing,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    if (allDone) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: Material(
              color: c.ink,
              borderRadius: BorderRadius.circular(2),
              child: InkWell(
                onTap: finishing ? null : onFinish,
                borderRadius: BorderRadius.circular(2),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'FINISH SESSION',
                      style: mono(context,
                          size: 12,
                          letterSpacing: 2.8,
                          color: c.paper,
                          weight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$doneCount / $total DONE',
            style: mono(context,
                size: 10, letterSpacing: 1.8, color: c.inkFaint),
          ),
        ],
      );
    }
    return Row(
      children: [
        Text(
          'REST · ${restSeconds}S',
          style: mono(context,
              size: 11, letterSpacing: 1.8, color: c.inkFaint),
        ),
        const Spacer(),
        Text(
          '$doneCount/$total DONE',
          style: mono(context,
              size: 11, letterSpacing: 1.8, color: c.inkFaint),
        ),
      ],
    );
  }
}

class _SetRow extends StatefulWidget {
  final int index;
  final SetSpec set;
  final bool isLast;
  final int? logged;
  final bool editing;
  final _Rest? rest;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<int> onEditChanged;
  final ValueChanged<int> onEditConfirm;
  final VoidCallback onEditCancel;
  final VoidCallback onRestDone;
  final VoidCallback onRestSkip;

  const _SetRow({
    required this.index,
    required this.set,
    required this.isLast,
    required this.logged,
    required this.editing,
    required this.rest,
    required this.onTap,
    required this.onLongPress,
    required this.onEditChanged,
    required this.onEditConfirm,
    required this.onEditCancel,
    required this.onRestDone,
    required this.onRestSkip,
  });

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    final done = widget.logged != null && !widget.editing;
    final logged = widget.logged;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.paperEdge, width: 1),
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              constraints: const BoxConstraints(minHeight: 88),
              child: widget.editing
                  ? _Stepper(
                      value: logged ?? widget.set.targetReps,
                      onChange: widget.onEditChanged,
                      onConfirm: widget.onEditConfirm,
                      onCancel: widget.onEditCancel,
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 46,
                          child: Text(
                            'SET ${widget.index + 1}',
                            style: mono(context,
                                size: 10,
                                letterSpacing: 2.0,
                                color: c.inkFaint),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '${done ? logged : widget.set.targetReps}',
                                    style: body(context,
                                        size: 44,
                                        weight: FontWeight.w500,
                                        letterSpacing: -1.8,
                                        height: 1.0,
                                        style: done &&
                                                logged != widget.set.targetReps
                                            ? FontStyle.italic
                                            : FontStyle.normal,
                                        color: done && logged == 0
                                            ? c.inkFaint
                                            : c.ink),
                                  ),
                                  if (widget.isLast && !done)
                                    Text(
                                      '+',
                                      style: body(context,
                                          size: 28,
                                          weight: FontWeight.w500,
                                          color: c.tea),
                                    ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'REPS',
                                    style: mono(context,
                                        size: 10,
                                        letterSpacing: 1.6,
                                        color: c.inkFaint),
                                  ),
                                ],
                              ),
                              if (done)
                                Positioned(
                                  left: -6,
                                  top: -4,
                                  child: IgnorePointer(
                                    child: InkTick(
                                      color: logged == 0 ? c.rose : c.stamp,
                                      size: 100,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _rightLabel(widget.set, logged, done, widget.isLast),
                          style: mono(context,
                              size: 10,
                              letterSpacing: 1.5,
                              color: c.inkFaint),
                        ),
                      ],
                    ),
            ),
          ),
          if (widget.rest != null)
            _InlineRest(
              startedAt: widget.rest!.startedAt,
              durationSeconds: widget.rest!.durationSeconds,
              onDone: widget.onRestDone,
              onSkip: widget.onRestSkip,
            ),
        ],
      ),
    );
  }

  String _rightLabel(SetSpec set, int? logged, bool done, bool isLast) {
    if (!done) return isLast ? 'MAX' : 'GOAL ${set.targetReps}';
    if (logged == 0) return 'SKIPPED';
    if (logged! > set.targetReps) return '+${logged - set.targetReps}';
    if (logged < set.targetReps) return '${logged - set.targetReps}';
    return 'DONE';
  }
}

class _Stepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChange;
  final ValueChanged<int> onConfirm;
  final VoidCallback onCancel;

  const _Stepper({
    required this.value,
    required this.onChange,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          _StepperBtn(
            label: '−',
            onTap: () => onChange((value - 1).clamp(0, 9999)),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 56,
            child: Center(
              child: Text(
                '$value',
                style: body(context,
                    size: 40,
                    weight: FontWeight.w500,
                    letterSpacing: -1.2,
                    height: 1.0,
                    color: c.ink),
              ),
            ),
          ),
          const SizedBox(width: 14),
          _StepperBtn(
            label: '+',
            onTap: () => onChange(value + 1),
          ),
          const Spacer(),
          TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'CANCEL',
              style: mono(context,
                  size: 10, letterSpacing: 2.0, color: c.inkFaint),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => onConfirm(value),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: c.ink,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                'LOG',
                style: mono(context,
                    size: 10, letterSpacing: 2.0, color: c.paper),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _StepperBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.paperEdge),
        ),
        child: Center(
          child: Text(
            label,
            style: body(context,
                size: 22,
                color: c.ink,
                height: 1.0,
                weight: FontWeight.w400),
          ),
        ),
      ),
    );
  }
}

class _InlineRest extends StatefulWidget {
  final DateTime startedAt;
  final int durationSeconds;
  final VoidCallback onDone;
  final VoidCallback onSkip;

  const _InlineRest({
    required this.startedAt,
    required this.durationSeconds,
    required this.onDone,
    required this.onSkip,
  });

  @override
  State<_InlineRest> createState() => _InlineRestState();
}

class _InlineRestState extends State<_InlineRest> {
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (t) {
      _tick();
    });
  }

  void _tick() {
    if (!mounted) return;
    final now = DateTime.now();
    final elapsed = now.difference(widget.startedAt);
    final total = Duration(seconds: widget.durationSeconds);
    setState(() => _elapsed = elapsed);
    if (elapsed >= total) {
      _ticker?.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone();
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    final total = Duration(seconds: widget.durationSeconds);
    final remaining = (total - _elapsed).inSeconds.clamp(0, 999);
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_elapsed.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 4, left: 4, right: 4),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              'rest ${remaining}s',
              style: mono(context,
                  size: 11, letterSpacing: 1.2, color: c.inkSoft),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(1),
              child: Container(
                height: 2,
                color: c.paperEdge,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(color: c.tea),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: widget.onSkip,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                'SKIP',
                style: mono(context,
                    size: 10, letterSpacing: 1.8, color: c.inkFaint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
