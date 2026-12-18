import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/models.dart';
import '../../../domain/task_repository.dart';

class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(this.preferences);
  final SharedPreferences preferences;

  @override
  List<Task> load() {
    final items = jsonDecode(preferences.getString('tasks') ?? '[]') as List;
    return [for (final item in items) Task.fromJson(item)];
  }

  @override
  Future<void> save(List<Task> tasks) async {
    if (!await preferences.setString('tasks', jsonEncode(tasks))) {
      throw StateError('Saving failed');
    }
  }
}
