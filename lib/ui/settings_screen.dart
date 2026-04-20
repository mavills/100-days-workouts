import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/state/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MethodSettings(
            title: 'Pushups',
            method: 'pushups',
            initialTestMax: state.pushups.initialTestMax,
            currentIndex: state.pushups.currentSessionIndex,
          ),
          const SizedBox(height: 24),
          _MethodSettings(
            title: 'Pullups',
            method: 'pullups',
            initialTestMax: state.pullups.initialTestMax,
            currentIndex: state.pullups.currentSessionIndex,
          ),
        ],
      ),
    );
  }
}

class _MethodSettings extends ConsumerStatefulWidget {
  final String title;
  final String method;
  final int? initialTestMax;
  final int currentIndex;

  const _MethodSettings({
    required this.title,
    required this.method,
    required this.initialTestMax,
    required this.currentIndex,
  });

  @override
  ConsumerState<_MethodSettings> createState() => _MethodSettingsState();
}

class _MethodSettingsState extends ConsumerState<_MethodSettings> {
  late final TextEditingController _maxController;
  late final TextEditingController _indexController;
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _maxController = TextEditingController(
      text: widget.initialTestMax?.toString() ?? '',
    );
    _indexController = TextEditingController(
      text: widget.currentIndex.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant _MethodSettings old) {
    super.didUpdateWidget(old);
    if (old.initialTestMax != widget.initialTestMax) {
      _maxController.text = widget.initialTestMax?.toString() ?? '';
    }
    if (old.currentIndex != widget.currentIndex) {
      _indexController.text = widget.currentIndex.toString();
    }
  }

  @override
  void dispose() {
    _maxController.dispose();
    _indexController.dispose();
    super.dispose();
  }

  Future<void> _saveMax() async {
    final parsed = int.tryParse(_maxController.text);
    if (parsed == null || parsed < 0) return;
    await ref
        .read(appStateProvider.notifier)
        .setInitialTestMax(widget.method, parsed);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved')),
      );
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset progress?'),
        content: Text(
          'Jump ${widget.title.toLowerCase()} back to Week 1 · Day 1. '
          'History is preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appStateProvider.notifier).resetProgress(widget.method);
    }
  }

  Future<void> _saveIndex() async {
    final parsed = int.tryParse(_indexController.text);
    if (parsed == null || parsed < 0) return;
    await ref
        .read(appStateProvider.notifier)
        .setCurrentSessionIndex(widget.method, parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _maxController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Initial test max reps',
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(onPressed: _saveMax, child: const Text('Save')),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _confirmReset,
          child: const Text('Reset progress'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => _showAdvanced = !_showAdvanced),
          child: Text(_showAdvanced ? 'Hide advanced' : 'Advanced'),
        ),
        if (_showAdvanced)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _indexController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jump to session index (0-based)',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(onPressed: _saveIndex, child: const Text('Jump')),
            ],
          ),
      ],
    );
  }
}
