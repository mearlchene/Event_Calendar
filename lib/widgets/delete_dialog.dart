import 'package:flutter/material.dart';

/// Returns true if the user confirmed the delete. [what] is "task", "event"...
Future<bool> showDeleteDialog(BuildContext context, {String what = 'task'}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.delete_outline, color: Color(0xFFE53935), size: 40),
      title: const Text('Are You Sure?'),
      content: Text(
          "Do you really want to delete this $what? This process can't be undone."),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFE53935),
            minimumSize: const Size(100, 44),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}
