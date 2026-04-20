import 'package:flutter/material.dart';

Future<int?> showActualRepsDialog(
  BuildContext context, {
  required int target,
  required bool isMaxOut,
  int? current,
}) {
  final controller = TextEditingController(
    text: (current ?? target).toString(),
  );
  return showDialog<int>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(isMaxOut ? 'Max-out set — how many?' : 'Actual reps'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: 'Target: $target'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final parsed = int.tryParse(controller.text);
            if (parsed != null && parsed >= 0) {
              Navigator.of(context).pop(parsed);
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
