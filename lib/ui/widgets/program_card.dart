import 'package:flutter/material.dart';
import 'package:workout_tracker/models/schedule.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';

class ProgramCard extends StatelessWidget {
  final String title;
  final MethodView view;
  final VoidCallback onTap;

  const ProgramCard({
    super.key,
    required this.title,
    required this.view,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    final session = view.currentSession;

    return _CardFrame(
      colors: c,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '— ${title.toUpperCase()}',
                  style: mono(context,
                      size: 10, letterSpacing: 2.5, color: c.inkFaint),
                ),
              ),
              Icon(Icons.chevron_right, size: 16, color: c.inkFaint),
            ],
          ),
          const SizedBox(height: 18),
          if (view.testMax == null)
            _SetupBody(c: c, context: context)
          else if (view.isComplete)
            _CompleteBody(c: c, context: context)
          else
            _ActiveBody(c: c, session: session!, context: context, view: view),
        ],
      ),
    );
  }
}

class _ActiveBody extends StatelessWidget {
  final PaperColors c;
  final BuildContext context;
  final MethodView view;
  final ScheduleSession session;
  const _ActiveBody({
    required this.c,
    required this.session,
    required this.context,
    required this.view,
  });

  @override
  Widget build(BuildContext _) {
    final sets = session.sets;
    final total = sets.fold<int>(0, (sum, s) => sum + s.targetReps);
    final totalLabel = '$total+ REPS';
    final setPreview = <InlineSpan>[];
    for (var i = 0; i < sets.length; i++) {
      final s = sets[i];
      final isLast = i == sets.length - 1;
      setPreview.add(TextSpan(text: '${s.targetReps}${isLast ? '+' : ''}'));
      if (!isLast) {
        setPreview.add(TextSpan(
          text: ' · ',
          style: mono(context, size: 13, letterSpacing: 0.3, color: c.inkFaint),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'Week ${session.week}',
              style: body(context,
                  size: 32,
                  weight: FontWeight.w500,
                  letterSpacing: -0.8,
                  height: 1.0,
                  color: c.ink),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '· Day ${session.day}',
                style: body(context,
                    size: 16,
                    color: c.inkSoft,
                    style: FontStyle.italic,
                    height: 1.0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: mono(context,
                      size: 13, letterSpacing: 0.3, color: c.inkSoft),
                  children: setPreview,
                ),
              ),
            ),
            Text(
              totalLabel,
              style: mono(context,
                  size: 11, letterSpacing: 1.5, color: c.inkFaint),
            ),
          ],
        ),
        if (view.lastCompletedAt != null) ...[
          const SizedBox(height: 14),
          Text(
            _lastLabel(view.lastCompletedAt!, DateTime.now()),
            style: mono(context,
                size: 10, letterSpacing: 1.8, color: c.inkFaint),
          ),
        ],
      ],
    );
  }

  String _lastLabel(DateTime last, DateTime now) {
    if (now.year == last.year &&
        now.month == last.month &&
        now.day == last.day) {
      return 'LAST · TODAY';
    }
    final diff = now.difference(last);
    if (diff.inDays < 2) return 'LAST · YESTERDAY';
    if (diff.inHours < 24) return 'LAST · RECENTLY';
    return 'LAST · ${diff.inDays} DAYS AGO';
  }
}

class _SetupBody extends StatelessWidget {
  final PaperColors c;
  final BuildContext context;
  const _SetupBody({required this.c, required this.context});

  @override
  Widget build(BuildContext _) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Begin here',
          style: body(context,
              size: 28,
              weight: FontWeight.w500,
              letterSpacing: -0.5,
              style: FontStyle.italic,
              color: c.ink),
        ),
        const SizedBox(height: 14),
        Text(
          'SET YOUR INITIAL TEST  ·  TAP TO OPEN',
          style: mono(context,
              size: 10, letterSpacing: 1.8, color: c.inkFaint),
        ),
      ],
    );
  }
}

class _CompleteBody extends StatelessWidget {
  final PaperColors c;
  final BuildContext context;
  const _CompleteBody({required this.c, required this.context});

  @override
  Widget build(BuildContext _) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Program complete',
          style: body(context,
              size: 28,
              weight: FontWeight.w500,
              letterSpacing: -0.5,
              style: FontStyle.italic,
              color: c.ink),
        ),
        const SizedBox(height: 14),
        Text(
          'TAP TO REVIEW OR RESET',
          style: mono(context,
              size: 10, letterSpacing: 1.8, color: c.inkFaint),
        ),
      ],
    );
  }
}

class _CardFrame extends StatelessWidget {
  final PaperColors colors;
  final VoidCallback onTap;
  final Widget child;

  const _CardFrame({
    required this.colors,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        splashColor: colors.paperEdge.withOpacity(0.4),
        highlightColor: colors.paperEdge.withOpacity(0.2),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: colors.paperEdge),
            boxShadow: [
              BoxShadow(
                color: colors.paperEdge,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          child: child,
        ),
      ),
    );
  }
}
