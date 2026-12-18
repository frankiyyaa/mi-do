import 'models.dart';

abstract interface class TaskRepository {
  List<Task> load();
  Future<void> save(List<Task> tasks);
}
