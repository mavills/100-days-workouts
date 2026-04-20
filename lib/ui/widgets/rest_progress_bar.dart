import 'dart:async';

import 'package:flutter/material.dart';

class RestProgressBar extends StatefulWidget {
  final int durationSeconds;
  const RestProgressBar({super.key, required this.durationSeconds});

  @override
  State<RestProgressBar> createState() => _RestProgressBarState();
}

class _RestProgressBarState extends State<RestProgressBar> {
  Timer? _ticker;
  DateTime? _startedAt;
  Duration _elapsed = Duration.zero;
  bool _running = false;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _ticker?.cancel();
      setState(() {
        _running = false;
        _elapsed = Duration.zero;
        _startedAt = null;
      });
      return;
    }
    _startedAt = DateTime.now();
    final total = Duration(seconds: widget.durationSeconds);
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (t) {
      if (!mounted) return;
      final elapsed = DateTime.now().difference(_startedAt!);
      setState(() => _elapsed = elapsed);
      if (elapsed >= total) t.cancel();
    });
    setState(() => _running = true);
  }

  @override
  Widget build(BuildContext context) {
    final total = Duration(seconds: widget.durationSeconds);
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_elapsed.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final seconds = _elapsed.inSeconds;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LinearProgressIndicator(value: _running ? progress : 0.0),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                _running
                    ? 'Rest: ${seconds}s / ${widget.durationSeconds}s'
                    : 'Rest timer idle',
              ),
            ),
            FilledButton(
              onPressed: _toggle,
              child: Text(_running ? 'Cancel' : 'Pause'),
            ),
          ],
        ),
      ],
    );
  }
}
