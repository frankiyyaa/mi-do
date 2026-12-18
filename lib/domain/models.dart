class Task {
  const Task(
    this.id,
    this.title,
    this.description, {
    this.done = false,
    this.completedAt,
  });
  final String id;
  final String title;
  final String description;
  final bool done;
  final DateTime? completedAt;

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    json['id'],
    json['title'],
    json['description'],
    done: json['done'],
    completedAt: DateTime.tryParse(json['completedAt'] ?? '')?.toLocal(),
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'done': done,
    if (completedAt != null)
      'completedAt': completedAt!.toUtc().toIso8601String(),
  };
}
