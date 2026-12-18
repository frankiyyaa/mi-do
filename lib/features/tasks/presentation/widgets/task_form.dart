import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../tasks_providers.dart';

Future<void> showTaskForm(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  constraints: const BoxConstraints(maxWidth: 620),
  builder: (_) => const TaskForm(),
);

class TaskForm extends ConsumerStatefulWidget {
  const TaskForm({super.key});
  @override
  ConsumerState<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<TaskForm> {
  final title = TextEditingController();
  final description = TextEditingController();
  final form = GlobalKey<FormState>();
  final titleFocus = FocusNode();
  final descriptionFocus = FocusNode();
  bool expanded = false;

  void toggleDescription() {
    setState(() => expanded = !expanded);
    (expanded ? descriptionFocus : titleFocus).requestFocus();
  }

  @override
  void dispose() {
    titleFocus.dispose();
    descriptionFocus.dispose();
    title.dispose();
    description.dispose();
    super.dispose();
  }

  void save() {
    if (!form.currentState!.validate()) {
      titleFocus.requestFocus();
      return;
    }
    ref.read(tasksProvider.notifier).submit(title.text, description.text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        10,
        8,
        10,
        MediaQuery.viewInsetsOf(context).bottom + 10,
      ),
      child: Material(
        color: const Color(0xff252525),
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 14, 12),
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: title,
                  focusNode: titleFocus,
                  textInputAction: TextInputAction.done,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Task name',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a title'
                      : null,
                  onFieldSubmitted: (_) => save(),
                ),
                if (expanded)
                  TextFormField(
                    controller: description,
                    focusNode: descriptionFocus,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => save(),
                    maxLines: 5,
                    minLines: 1,
                    style: const TextStyle(color: Colors.white70),
                    decoration: const InputDecoration(
                      hintText: 'Add details',
                      border: InputBorder.none,
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Semantics(
                        expanded: expanded,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: expanded
                                ? Theme.of(context).colorScheme.primary
                                : Colors.white70,
                            backgroundColor: Colors.white10,
                            minimumSize: const Size(0, 36),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          onPressed: toggleDescription,
                          icon: Icon(
                            !expanded && description.text.trim().isNotEmpty
                                ? Icons.check
                                : Icons.notes_rounded,
                            size: 20,
                          ),
                          label: const Text(
                            'Description',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size.square(44),
                      ),
                      onPressed: save,
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        semanticLabel: 'Save task',
                        size: 25,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
