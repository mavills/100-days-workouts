import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/history_screen.dart';
import 'package:workout_tracker/ui/program_screen.dart';
import 'package:workout_tracker/ui/theme/paper_background.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';
import 'package:workout_tracker/ui/widgets/program_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = PaperTheme.of(context);
    final pushups = ref.watch(pushupsViewProvider);
    final pullups = ref.watch(pullupsViewProvider);

    final now = DateTime.now();
    final weekday = DateFormat('EEEE').format(now);
    final monthDay = DateFormat('MMMM d').format(now);

    return Scaffold(
      backgroundColor: c.paper,
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 28),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '— TODAY',
                            style: mono(context,
                                size: 11,
                                letterSpacing: 2.4,
                                color: c.inkFaint),
                          ),
                          const SizedBox(height: 10),
                          RichText(
                            text: TextSpan(
                              style: body(context,
                                  size: 28,
                                  weight: FontWeight.w500,
                                  height: 1.12,
                                  letterSpacing: -0.56,
                                  color: c.ink,
                                  style: FontStyle.italic),
                              children: [
                                TextSpan(text: '$weekday,\n'),
                                TextSpan(
                                  text: '$monthDay.',
                                  style: body(context,
                                      size: 28,
                                      weight: FontWeight.w400,
                                      height: 1.12,
                                      letterSpacing: -0.56,
                                      color: c.inkSoft),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _HeaderIconButton(
                      icon: Icons.history,
                      color: c.inkSoft,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const HistoryScreen()),
                      ),
                    ),
                  ],
                ),
              ),
              ProgramCard(
                title: 'Pushups',
                view: pushups,
                onTap: () => _openProgram(context, 'pushups'),
              ),
              const SizedBox(height: 16),
              ProgramCard(
                title: 'Pullups',
                view: pullups,
                onTap: () => _openProgram(context, 'pullups'),
              ),
              const SizedBox(height: 44),
              Center(
                child: Text(
                  '· · ·',
                  style: mono(context,
                      size: 10, letterSpacing: 2.0, color: c.inkFaint),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openProgram(BuildContext context, String method) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProgramScreen(method: method)),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _HeaderIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: color),
      splashRadius: 18,
    );
  }
}
