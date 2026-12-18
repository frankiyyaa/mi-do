import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models.dart';
import '../../../domain/task_repository.dart';

final repositoryProvider = Provider<TaskRepository>(
  (ref) => throw StateError('Missing repository'),
);
final tasksProvider = NotifierProvider<Tasks, List<Task>>(Tasks.new);
final saveErrorProvider = NotifierProvider<SaveError, bool>(SaveError.new);

class SaveError extends Notifier<bool> {
  @override
  bool build() => false;
  void update(bool failed) => state = failed;
}

class Tasks extends Notifier<List<Task>> {
  Future<void> _pending = Future.value();

  @override
  List<Task> build() => ref.watch(repositoryProvider).load();

  void submit(String title, String description, {Task? original}) {
    if (title.trim().isEmpty) return;
    final id = original?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
    final task = Task(
      id,
      title.trim(),
      description.trim(),
      done: original?.done ?? false,
      completedAt: original?.completedAt,
    );
    if (original == null) {
      _commit([task, ...state]);
    } else {
      _replace(task);
    }
  }

  void toggle(Task task) => _replace(
    Task(
      task.id,
      task.title,
      task.description,
      done: !task.done,
      completedAt: task.done ? null : DateTime.now(),
    ),
  );

  void undoCompletion(String id) {
    final task = state.where((item) => item.id == id && item.done).firstOrNull;
    if (task != null) toggle(task);
  }

  void delete(String id) =>
      _commit(state.where((item) => item.id != id).toList());

  void _replace(Task task) =>
      _commit([for (final item in state) item.id == task.id ? task : item]);

  void _commit(List<Task> tasks) {
    state = tasks;
    final repository = ref.read(repositoryProvider);
    _pending = _pending.then((_) async {
      var failed = false;
      try {
        await repository.save(tasks);
      } catch (_) {
        failed = true;
      }
      if (ref.mounted) ref.read(saveErrorProvider.notifier).update(failed);
    });
  }
}
