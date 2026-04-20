import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/data/pullups_schedule.dart';
import 'package:workout_tracker/data/pushups_schedule.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/session_screen.dart';
import 'package:workout_tracker/ui/theme/paper_background.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';

class ProgramScreen extends ConsumerWidget {
  final String method;
  const ProgramScreen({super.key, required this.method});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    final view = method == 'pushups'
        ? ref.watch(pushupsViewProvider)
        : ref.watch(pullupsViewProvider);
    final table = method == 'pushups' ? pushupsSchedule : pullupsSchedule;
    final sessions = view.testMax == null
        ? const <ScheduleSession>[]
        : table[view.column];

    final title = method == 'pushups' ? 'Pushups' : 'Pullups';

    return Scaffold(
      backgroundColor: c.paper,
      body: PaperBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _Header(title: title, view: view),
              ),
              if (view.testMax == null)
                SliverToBoxAdapter(
                    child: _FirstRun(method: method, title: title))
              else ...[
                if (view.isComplete)
                  SliverToBoxAdapter(
                    child: _CompletionBanner(
                      method: method,
                      title: title,
                      currentMax: view.testMax!,
                    ),
                  ),
                _SessionList(
                  sessions: sessions,
                  currentIndex: view.currentIndex,
                  method: method,
                  title: title,
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  final String title;
  final MethodView view;
  const _Header({required this.title, required this.view});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _BackButton(),
              const Spacer(),
              if (view.testMax != null && !view.isComplete)
                Text(
                  'DAY ${view.currentIndex + 1} / ${view.scheduleLength}',
                  style: mono(context,
                      size: 10, letterSpacing: 2.0, color: view.testMax == null ? c.inkFaint : c.inkFaint),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            '— ${title.toUpperCase()}',
            style: mono(context,
                size: 11, letterSpacing: 2.4, color: c.inkFaint),
          ),
          const SizedBox(height: 8),
          Text(
            view.isComplete ? 'Done, beautifully.' : 'The challenge.',
            style: body(context,
                size: 34,
                weight: FontWeight.w500,
                letterSpacing: -0.85,
                height: 1.08,
                style: FontStyle.italic,
                color: c.ink),
          ),
          if (view.testMax != null) ...[
            const SizedBox(height: 16),
            _TestMaxEditor(
              method: title == 'Pushups' ? 'pushups' : 'pullups',
              currentMax: view.testMax!,
            ),
            if (view.needsRetestNudge && view.upcomingStageLabel != null) ...[
              const SizedBox(height: 6),
              _RetestNudge(
                method: title == 'Pushups' ? 'pushups' : 'pullups',
                label: view.upcomingStageLabel!,
              ),
            ],
            if (title == 'Pullups' && view.testMax! < 6) ...[
              const SizedBox(height: 10),
              _AssistedHint(),
            ],
            const SizedBox(height: 6),
            _ResetButton(
              method: title == 'Pushups' ? 'pushups' : 'pullups',
              title: title,
            ),
          ],
        ],
      ),
    );
  }
}

class _ResetButton extends ConsumerWidget {
  final String method;
  final String title;
  const _ResetButton({required this.method, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    return InkWell(
      onTap: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: c.paper,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(color: c.paperEdge),
            ),
            title: Text(
              'Reset the challenge?',
              style: body(context,
                  size: 22,
                  weight: FontWeight.w500,
                  style: FontStyle.italic,
                  color: c.ink),
            ),
            content: Text(
              'Back to Week 1 · Day 1 for $title. Your history is kept.',
              style: body(context, size: 14, color: c.inkSoft, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'CANCEL',
                  style: mono(context,
                      size: 10, letterSpacing: 2.0, color: c.inkFaint),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  'RESET',
                  style: mono(context,
                      size: 10, letterSpacing: 2.0, color: c.rose),
                ),
              ),
            ],
          ),
        );
        if (confirmed == true) {
          await ref.read(appStateProvider.notifier).resetProgress(method);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          'RESET PROGRESS',
          style: mono(context,
              size: 11, letterSpacing: 2.0, color: c.inkFaint),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return InkWell(
      onTap: () => Navigator.of(context).maybePop(),
      child: Padding(
        padding: const EdgeInsets.all(4),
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
    );
  }
}

class _TestMaxEditor extends ConsumerStatefulWidget {
  final String method;
  final int currentMax;
  const _TestMaxEditor({required this.method, required this.currentMax});

  @override
  ConsumerState<_TestMaxEditor> createState() => _TestMaxEditorState();
}

class _TestMaxEditorState extends ConsumerState<_TestMaxEditor> {
  bool _editing = false;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentMax.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    if (!_editing) {
      return InkWell(
        onTap: () {
          _controller.text = widget.currentMax.toString();
          setState(() => _editing = true);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Text(
                'TEST MAX · ',
                style: mono(context,
                    size: 11, letterSpacing: 2.0, color: c.inkFaint),
              ),
              Text(
                '${widget.currentMax} REPS',
                style: mono(context,
                    size: 11, letterSpacing: 2.0, color: c.inkSoft),
              ),
              const SizedBox(width: 10),
              Text(
                'TAP TO RETEST',
                style: mono(context,
                    size: 9, letterSpacing: 2.0, color: c.inkFaint),
              ),
            ],
          ),
        ),
      );
    }
    return Row(
      children: [
        Text(
          'TEST MAX ·',
          style: mono(context,
              size: 11, letterSpacing: 2.0, color: c.inkFaint),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: body(context, size: 18, color: c.ink, weight: FontWeight.w500),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: c.paperEdge),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: c.ink),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _InkButton(
          label: 'SAVE',
          onTap: () async {
            final parsed = int.tryParse(_controller.text);
            if (parsed == null || parsed < 0) return;
            await ref
                .read(appStateProvider.notifier)
                .setInitialTestMax(widget.method, parsed);
            if (mounted) setState(() => _editing = false);
          },
        ),
        const SizedBox(width: 6),
        InkWell(
          onTap: () => setState(() => _editing = false),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              'CANCEL',
              style: mono(context,
                  size: 10, letterSpacing: 2.0, color: c.inkFaint),
            ),
          ),
        ),
      ],
    );
  }
}

class _InkButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _InkButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: c.ink,
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(
          label,
          style: mono(context, size: 10, letterSpacing: 2.0, color: c.paper),
        ),
      ),
    );
  }
}

class _FirstRun extends ConsumerStatefulWidget {
  final String method;
  final String title;
  const _FirstRun({required this.method, required this.title});

  @override
  ConsumerState<_FirstRun> createState() => _FirstRunState();
}

class _FirstRunState extends ConsumerState<_FirstRun> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Do as many ${widget.title.toLowerCase()} as you can in one clean set, then enter the number. The program calibrates itself to where you are.',
            style: body(context,
                size: 14, color: c.inkSoft, height: 1.5),
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'I did',
                style: mono(context,
                    size: 11, letterSpacing: 2.0, color: c.inkFaint),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  style: body(context,
                      size: 28,
                      weight: FontWeight.w500,
                      letterSpacing: -0.5,
                      color: c.ink),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: '0',
                    hintStyle: body(context,
                        size: 28,
                        weight: FontWeight.w500,
                        color: c.inkFaint),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: c.paperEdge),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: c.ink, width: 1.4),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'reps',
                  style: mono(context,
                      size: 11, letterSpacing: 1.5, color: c.inkSoft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _InkButton(
            label: 'BEGIN',
            onTap: () async {
              final parsed = int.tryParse(_controller.text);
              if (parsed == null || parsed < 0) return;
              await ref
                  .read(appStateProvider.notifier)
                  .setInitialTestMax(widget.method, parsed);
            },
          ),
        ],
      ),
    );
  }
}

class _SessionList extends ConsumerWidget {
  final List<ScheduleSession> sessions;
  final int currentIndex;
  final String method;
  final String title;

  const _SessionList({
    required this.sessions,
    required this.currentIndex,
    required this.method,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    // Group by week
    final byWeek = <int, List<int>>{};
    for (var i = 0; i < sessions.length; i++) {
      byWeek.putIfAbsent(sessions[i].week, () => []).add(i);
    }
    final weeks = byWeek.keys.toList()..sort();

    return SliverList.builder(
      itemCount: weeks.length,
      itemBuilder: (context, wi) {
        final week = weeks[wi];
        final indices = byWeek[week]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Row(
                children: [
                  Text(
                    'WEEK ${_weekToRoman(week)}',
                    style: mono(context,
                        size: 10, letterSpacing: 2.4, color: c.inkFaint),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: c.paperEdge,
                    ),
                  ),
                ],
              ),
            ),
            for (final i in indices)
              _SessionRow(
                index: i,
                session: sessions[i],
                state: i < currentIndex
                    ? _RowState.completed
                    : i == currentIndex
                        ? _RowState.current
                        : _RowState.upcoming,
                onTap: () => _handleTap(context, ref, i),
              ),
          ],
        );
      },
    );
  }

  Future<void> _handleTap(BuildContext context, WidgetRef ref, int idx) async {
    if (idx == currentIndex) {
      _startSession(context);
      return;
    }
    final c = PaperTheme.of(context);
    final jump = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: c.paperEdge),
        ),
        title: Text(
          idx < currentIndex ? 'Revisit this day?' : 'Skip ahead?',
          style: body(context,
              size: 22,
              weight: FontWeight.w500,
              style: FontStyle.italic,
              color: c.ink),
        ),
        content: Text(
          idx < currentIndex
              ? 'Your position will jump back to Week ${sessions[idx].week} · Day ${sessions[idx].day}. History is preserved.'
              : 'Your position will jump to Week ${sessions[idx].week} · Day ${sessions[idx].day}.',
          style: body(context, size: 14, color: c.inkSoft, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'CANCEL',
              style: mono(context,
                  size: 10, letterSpacing: 2.0, color: c.inkFaint),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'JUMP',
              style: mono(context, size: 10, letterSpacing: 2.0, color: c.ink),
            ),
          ),
        ],
      ),
    );
    if (jump == true) {
      await ref
          .read(appStateProvider.notifier)
          .setCurrentSessionIndex(method, idx);
      if (context.mounted) _startSession(context);
    }
  }

  void _startSession(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SessionScreen(method: method)),
    );
  }
}

String _weekToRoman(int n) {
  const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];
  if (n < 1 || n > roman.length) return n.toString();
  return roman[n - 1];
}

enum _RowState { completed, current, upcoming }

class _SessionRow extends StatelessWidget {
  final int index;
  final ScheduleSession session;
  final _RowState state;
  final VoidCallback onTap;
  const _SessionRow({
    required this.index,
    required this.session,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    final isCurrent = state == _RowState.current;
    final isDone = state == _RowState.completed;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: c.paperEdge, width: 0.5),
          ),
          color: isCurrent ? c.paperDeep : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 50,
              child: Text(
                'DAY ${session.day}',
                style: mono(context,
                    size: 10,
                    letterSpacing: 2.0,
                    color: isDone ? c.inkFaint : c.inkSoft),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SetsInline(sets: session.sets, faded: isDone),
            ),
            const SizedBox(width: 10),
            if (isCurrent)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'START',
                    style: mono(context,
                        size: 10,
                        letterSpacing: 2.0,
                        color: c.ink,
                        weight: FontWeight.w600),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 14, color: c.ink),
                ],
              )
            else if (isDone)
              Text(
                'DONE',
                style: mono(context,
                    size: 10, letterSpacing: 2.0, color: c.moss),
              )
            else
              Icon(Icons.chevron_right, size: 14, color: c.inkFaint),
          ],
        ),
      ),
    );
  }
}

class _RetestNudge extends ConsumerWidget {
  final String method;
  final String label;
  const _RetestNudge({required this.method, required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: mono(context,
                size: 10, letterSpacing: 2.0, color: c.tea),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () async {
              await ref
                  .read(appStateProvider.notifier)
                  .acknowledgeStage(method);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                'SKIP',
                style: mono(context,
                    size: 10, letterSpacing: 2.0, color: c.inkFaint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssistedHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return Text(
      'Under 6 reps? Follow the schedule using assisted or negative reps, and retest when your clean max reaches 6.',
      style: body(context,
          size: 13, color: c.inkSoft, height: 1.5, style: FontStyle.italic),
    );
  }
}

class _CompletionBanner extends ConsumerWidget {
  final String method;
  final String title;
  final int currentMax;
  const _CompletionBanner({
    required this.method,
    required this.title,
    required this.currentMax,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    final isPullups = method == 'pullups';
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: c.paperEdge),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isPullups ? '— BUCKET COMPLETE' : '— PROGRAM COMPLETE',
              style: mono(context,
                  size: 10, letterSpacing: 2.4, color: c.moss),
            ),
            const SizedBox(height: 8),
            Text(
              isPullups
                  ? 'Retest to jump to the next bucket.'
                  : 'Six weeks done. Reset any time to run it through again.',
              style: body(context,
                  size: 16, color: c.inkSoft, height: 1.45),
            ),
            if (isPullups) ...[
              const SizedBox(height: 14),
              _BucketRetestForm(currentMax: currentMax),
            ],
          ],
        ),
      ),
    );
  }
}

class _BucketRetestForm extends ConsumerStatefulWidget {
  final int currentMax;
  const _BucketRetestForm({required this.currentMax});

  @override
  ConsumerState<_BucketRetestForm> createState() => _BucketRetestFormState();
}

class _BucketRetestFormState extends ConsumerState<_BucketRetestForm> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.currentMax.toString());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'NEW MAX',
          style: mono(context, size: 10, letterSpacing: 2.0, color: c.inkFaint),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            style: body(context,
                size: 22, weight: FontWeight.w500, color: c.ink),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: c.paperEdge),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: c.ink),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _InkButton(
          label: 'CONTINUE',
          onTap: () async {
            final parsed = int.tryParse(_controller.text);
            if (parsed == null || parsed < 0) return;
            await ref
                .read(appStateProvider.notifier)
                .setInitialTestMax('pullups', parsed);
          },
        ),
      ],
    );
  }
}

class _SetsInline extends StatelessWidget {
  final List<SetSpec> sets;
  final bool faded;
  const _SetsInline({required this.sets, required this.faded});

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    final spans = <InlineSpan>[];
    for (var i = 0; i < sets.length; i++) {
      final s = sets[i];
      final isLast = i == sets.length - 1;
      spans.add(TextSpan(text: '${s.targetReps}${isLast ? '+' : ''}'));
      if (!isLast) {
        spans.add(TextSpan(
          text: ' · ',
          style: mono(context,
              size: 12,
              letterSpacing: 0.2,
              color: faded ? c.inkFaint : c.inkFaint),
        ));
      }
    }
    return RichText(
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: mono(context,
            size: 12,
            letterSpacing: 0.2,
            color: faded ? c.inkFaint : c.inkSoft),
        children: spans,
      ),
    );
  }
}
