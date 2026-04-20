import 'package:flutter/material.dart';
import 'package:workout_tracker/state/providers.dart';

class MethodCard extends StatelessWidget {
  final String title;
  final MethodView view;
  final VoidCallback? onTap;
  final VoidCallback? onSetupTap;

  const MethodCard({
    super.key,
    required this.title,
    required this.view,
    this.onTap,
    this.onSetupTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (view.testMax == null) {
      return Card(
        child: InkWell(
          onTap: onSetupTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text('Tap to set up', style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward),
              ],
            ),
          ),
        ),
      );
    }

    if (view.isComplete) {
      return Card(
        child: InkWell(
          onTap: onSetupTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('Program complete', style: textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text('Tap to reset', style: textTheme.bodySmall),
              ],
            ),
          ),
        ),
      );
    }

    final session = view.currentSession;
    if (session == null) {
      return Card(
        child: InkWell(
          onTap: onSetupTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('Tap to set up', style: textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      );
    }
    final now = DateTime.now();
    final lastText = _lastText(view.lastCompletedAt, now);
    final restSuggested = view.lastCompletedAt != null &&
        now.difference(view.lastCompletedAt!).inHours < 24;
    final hint = restSuggested ? 'recommended rest' : 'ready';
    final hintColor = restSuggested ? Colors.amber[800] : Colors.green[700];

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(session.label, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('Last session: $lastText', style: textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(hint, style: textTheme.bodyMedium?.copyWith(color: hintColor)),
            ],
          ),
        ),
      ),
    );
  }

  static String _lastText(DateTime? last, DateTime now) {
    if (last == null) return 'never';
    if (now.year == last.year && now.month == last.month && now.day == last.day) {
      return 'today';
    }
    final diff = now.difference(last);
    if (diff.inDays < 2) return 'yesterday';
    return '${diff.inDays} days ago';
  }
}
