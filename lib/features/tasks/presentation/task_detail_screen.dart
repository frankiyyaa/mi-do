import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models.dart';
import 'tasks_providers.dart';
import 'widgets/task_actions.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref
        .watch(tasksProvider)
        .where((item) => item.id == id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Task details')),
      body: task == null
          ? const Center(child: Text('Task unavailable'))
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          child: _InlineEditor(
                            key: ValueKey(task.id),
                            task: task,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: FilledButton.icon(
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            toggleTask(context, ref, task);
                          },
                          icon: Icon(task.done ? Icons.undo : Icons.check),
                          label: Text(
                            task.done ? 'Reopen task' : 'Mark complete',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _InlineEditor extends ConsumerStatefulWidget {
  const _InlineEditor({super.key, required this.task});
  final Task task;
  @override
  ConsumerState<_InlineEditor> createState() => _InlineEditorState();
}

class _InlineEditorState extends ConsumerState<_InlineEditor> {
  late final title = TextEditingController(text: widget.task.title);
  late final description = TextEditingController(text: widget.task.description);

  void save(String _) {
    final task = widget.task;
    ref
        .read(tasksProvider.notifier)
        .submit(
          title.text.trim().isEmpty ? task.title : title.text,
          description.text,
          original: task,
        );
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Focus(
        onFocusChange: (focused) {
          if (!focused && title.text.trim().isEmpty) {
            title.text = widget.task.title;
          }
        },
        child: TextField(
          controller: title,
          onChanged: save,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLines: null,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w600),
          decoration: const InputDecoration(
            hintText: 'Task title',
            border: InputBorder.none,
          ),
        ),
      ),
      const Divider(height: 16, color: Colors.white12),
      TextField(
        controller: description,
        onChanged: save,
        minLines: 3,
        maxLines: null,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(
          fontSize: 16,
          height: 1.5,
          color: Colors.white70,
        ),
        decoration: const InputDecoration(
          hintText: 'Add description',
          border: InputBorder.none,
        ),
      ),
    ],
  );
}
