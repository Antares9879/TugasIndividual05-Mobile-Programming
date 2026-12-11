enum TaskPriority {
  low,
  medium,
  high;

  String get label => switch (this) {
    TaskPriority.low => 'Rendah',
    TaskPriority.medium => 'Sedang',
    TaskPriority.high => 'Tinggi',
  };
}

enum TaskFilter {
  all,
  active,
  completed;

  String get label => switch (this) {
    TaskFilter.all => 'Semua',
    TaskFilter.active => 'Aktif',
    TaskFilter.completed => 'Selesai',
  };
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.priority,
    this.isDone = false,
  });

  final String id;
  final String title;
  final TaskPriority priority;
  final bool isDone;

  Task copyWith({bool? isDone}) {
    return Task(
      id: id,
      title: title,
      priority: priority,
      isDone: isDone ?? this.isDone,
    );
  }
}
