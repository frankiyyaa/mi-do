import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/models.dart';
import '../tasks_providers.dart';

void toggleTask(BuildContext context, WidgetRef ref, Task task) {
  final tasks = ref.read(tasksProvider.notifier);
  tasks.toggle(task);
  final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
  if (!task.done) {
    messenger.showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 2),
        content: const Text('Completed.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => tasks.undoCompletion(task.id),
        ),
      ),
    );
  }
}

Future<bool?> confirmDelete(BuildContext context, Task task) {
  final actionStyle = FilledButton.styleFrom(
    minimumSize: const Size(96, 48),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  );
  return showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Delete task?'),
      content: Text(task.title, maxLines: 4, overflow: TextOverflow.ellipsis),
      actions: [
        FilledButton(
          style: actionStyle.copyWith(
            backgroundColor: const WidgetStatePropertyAll(Colors.white10),
          ),
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: actionStyle,
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

String completionLabel(BuildContext context, Task task) {
  final date = task.completedAt;
  if (date == null) return 'Completed';
  final locale = MaterialLocalizations.of(context);
  return '${locale.formatMediumDate(date)} · ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
}
