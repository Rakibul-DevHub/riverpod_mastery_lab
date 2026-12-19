import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_mastery_lab/core/models/task_item.dart';

const List<TaskItem> _initialDemoTasks = [
  TaskItem(
    id: 101,
    title: 'Review Clean Architecture layers',
    isDone: true,
    notes:
        'Ensure data sources and repositories are injected via keepAlive providers.',
  ),
  TaskItem(
    id: 102,
    title: 'Build derived stats with .select()',
    isDone: false,
    notes: 'Avoid rebuilding the task list whenever the focus timer ticks.',
  ),
  TaskItem(
    id: 103,
    title: 'Test autoDispose on timer hide',
    isDone: false,
    notes: 'Confirm ref.onDispose() cancels the stream/timer cleanly.',
  ),
];

/// Section 4: Active filter chip state (All / Active / Done).
class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => TaskFilter.all;

  void setFilter(TaskFilter filter) => state = filter;
}

final taskFilterProvider = NotifierProvider<TaskFilterNotifier, TaskFilter>(
  TaskFilterNotifier.new,
);

/// Section 4: AsyncNotifier managing the task list with AsyncValue.guard().
class TaskListNotifier extends AsyncNotifier<List<TaskItem>> {
  List<TaskItem> _cachedTasks = List<TaskItem>.from(_initialDemoTasks);

  @override
  Future<List<TaskItem>> build() async {
    return _cachedTasks;
  }

  Future<void> addTask(String rawTitle) async {
    final title = rawTitle.trim();
    if (title.isEmpty) return;

    state = await AsyncValue.guard(() async {
      final newTask = TaskItem(
        id: DateTime.now().millisecondsSinceEpoch % 10000,
        title: title,
        isDone: false,
        notes: 'Tap to edit details or add extra context for this task.',
      );
      _cachedTasks = [newTask, ..._cachedTasks];
      return _cachedTasks;
    });
  }

  Future<void> toggleTaskDone(int taskId) async {
    state = await AsyncValue.guard(() async {
      _cachedTasks = _cachedTasks.map((task) {
        if (task.id != taskId) return task;
        return task.copyWith(isDone: !task.isDone);
      }).toList();
      return _cachedTasks;
    });
  }

  Future<void> markTaskDone(int taskId) async {
    state = await AsyncValue.guard(() async {
      _cachedTasks = _cachedTasks.map((task) {
        if (task.id != taskId) return task;
        return task.copyWith(isDone: true);
      }).toList();
      return _cachedTasks;
    });
  }

  Future<void> deleteTask(int taskId) async {
    state = await AsyncValue.guard(() async {
      _cachedTasks = _cachedTasks.where((task) => task.id != taskId).toList();
      return _cachedTasks;
    });
  }

  Future<void> simulateAsyncReload({required bool shouldError}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await Future<void>.delayed(const Duration(milliseconds: 750));
      if (shouldError) {
        throw Exception('Simulated network error while loading tasks');
      }
      return _cachedTasks;
    });
  }
}

final taskListProvider = AsyncNotifierProvider<TaskListNotifier, List<TaskItem>>(
  TaskListNotifier.new,
);

/// Derived AsyncValue combining [taskListProvider] and [taskFilterProvider].
final filteredTasksProvider = Provider<AsyncValue<List<TaskItem>>>((ref) {
  final tasksAsync = ref.watch(taskListProvider);
  final activeFilter = ref.watch(taskFilterProvider);

  return tasksAsync.whenData((tasks) {
    return switch (activeFilter) {
      TaskFilter.all => tasks,
      TaskFilter.active => tasks.where((task) => !task.isDone).toList(),
      TaskFilter.done => tasks.where((task) => task.isDone).toList(),
    };
  });
});
