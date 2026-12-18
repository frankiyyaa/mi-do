import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'tasks_providers.dart';
import 'widgets/task_actions.dart';
import 'widgets/task_form.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(tasksProvider);
    final active = all.where((task) => !task.done).toList();
    final completed = all.where((task) => task.done).toList()
      ..sort(
        (a, b) => (b.completedAt?.millisecondsSinceEpoch ?? 0).compareTo(
          a.completedAt?.millisecondsSinceEpoch ?? 0,
        ),
      );
    ref.listen(saveErrorProvider, (_, failed) {
      if (failed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save changes on this device.'),
          ),
        );
      }
    });
    return Scaffold(
      appBar: AppBar(title: const Text('Inbox')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add task',
        onPressed: () => showTaskForm(context),
        child: const Icon(Icons.add, size: 30),
      ),
      body: SafeArea(
        child: all.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 44, color: accent),
                    SizedBox(height: 14),
                    Text('No tasks left', style: TextStyle(fontSize: 18)),
                  ],
                ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 96),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            _TaskGroup(tasks: active),
                            if (completed.isNotEmpty)
                              _CompletedSection(tasks: completed),
                          ],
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

class _CompletedSection extends StatefulWidget {
  const _CompletedSection({required this.tasks});
  final List<Task> tasks;

  @override
  State<_CompletedSection> createState() => _CompletedSectionState();
}

class _CompletedSectionState extends State<_CompletedSection> {
  bool expanded = true;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverToBoxAdapter(
        child: Semantics(
          expanded: expanded,
          child: TextButton(
            style: const ButtonStyle(
              overlayColor: WidgetStatePropertyAll(Colors.transparent),
              splashFactory: NoSplash.splashFactory,
              foregroundColor: WidgetStateColor.fromMap({
                WidgetState.pressed: Colors.white,
                WidgetState.focused: accent,
                WidgetState.hovered: Colors.white,
                WidgetState.any: Colors.white70,
              }),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 10),
              ),
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
            ),
            onPressed: () => setState(() => expanded = !expanded),
            child: Row(
              children: [
                Text('Completed (${widget.tasks.length})'),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: expanded ? 0 : -0.25,
                  duration: const Duration(milliseconds: 160),
                  child: const Icon(Icons.keyboard_arrow_down, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
      if (expanded) _TaskGroup(tasks: widget.tasks),
    ],
  );
}

class _TaskGroup extends StatelessWidget {
  const _TaskGroup({required this.tasks});
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) => SliverList.separated(
    itemCount: tasks.length,
    separatorBuilder: (_, _) => const SizedBox(height: 2),
    itemBuilder: (_, index) => _TaskRow(
      key: ValueKey(tasks[index].id),
      task: tasks[index],
      first: index == 0,
      last: index == tasks.length - 1,
    ),
  );
}

class _TaskRow extends ConsumerStatefulWidget {
  const _TaskRow({
    super.key,
    required this.task,
    required this.first,
    required this.last,
  });
  final bool first;
  final bool last;
  final Task task;

  @override
  ConsumerState<_TaskRow> createState() => _TaskRowState();
}

class _TaskRowState extends ConsumerState<_TaskRow>
    with SingleTickerProviderStateMixin {
  late final swipe = AnimationController(vsync: this, upperBound: 0.8);
  bool returning = false;

  @override
  void dispose() {
    swipe.dispose();
    super.dispose();
  }

  void slide(DragUpdateDetails details) {
    if (returning) return;
    swipe.value -= details.delta.dx / context.size!.width;
  }

  Future<void> settle({bool cancelled = false}) async {
    if (returning || swipe.value == 0) return;
    returning = true;
    await swipe.animateBack(
      0,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
    returning = false;
    if (!mounted || cancelled || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final remove = await confirmDelete(context, widget.task);
    if (mounted && remove == true) {
      ref.read(tasksProvider.notifier).delete(widget.task.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    const outer = Radius.circular(16);
    const inner = Radius.circular(4);
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: widget.first ? outer : inner,
        bottom: widget.last ? outer : inner,
      ),
      child: GestureDetector(
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragUpdate: slide,
        onHorizontalDragEnd: (_) => settle(),
        onHorizontalDragCancel: () => settle(cancelled: true),
        child: Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(
                color: coral,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 22),
                    child: Icon(Icons.delete_outline, color: Colors.white),
                  ),
                ),
              ),
            ),
            SlideTransition(
              position: swipe.drive(
                Tween(begin: Offset.zero, end: const Offset(-1, 0)),
              ),
              child: Material(
                color: panel,
                child: ListTile(
                  contentPadding: const EdgeInsets.only(left: 4, right: 16),
                  horizontalTitleGap: 4,
                  minVerticalPadding: 6,
                  leading: IconButton(
                    tooltip: task.done ? 'Reopen task' : 'Complete task',
                    icon: task.done
                        ? const Icon(
                            Icons.check_circle,
                            color: accent,
                            size: 22,
                          )
                        : Container(
                            width: 21,
                            height: 21,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white60,
                                width: 1.3,
                              ),
                            ),
                          ),
                    onPressed: () => toggleTask(context, ref, task),
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 17,
                      color: task.done ? Colors.white60 : Colors.white,
                    ),
                  ),
                  subtitle: !task.done
                      ? null
                      : Text(
                          completionLabel(context, task),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                  onTap: () => context.push('/tasks/${task.id}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
