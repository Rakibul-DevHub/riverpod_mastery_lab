enum TaskFilter {
  all('All'),
  active('Active'),
  done('Done');

  const TaskFilter(this.label);
  final String label;
}

enum TasksLoadStatus { data, loading, error }

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.isDone = false,
    this.notes = '',
  });

  final int id;
  final String title;
  final bool isDone;
  final String notes;

  TaskItem copyWith({
    int? id,
    String? title,
    bool? isDone,
    String? notes,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      notes: notes ?? this.notes,
    );
  }
}
