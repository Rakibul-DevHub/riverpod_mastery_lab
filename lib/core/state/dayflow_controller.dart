import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_mastery_lab/core/models/task_item.dart';

/// Central state controller for the DayFlow single-screen workspace.
class DayFlowController extends ChangeNotifier {
  DayFlowController();

  // 1) Theme state
  bool isDarkMode = false;

  // 2) Task list state
  List<TaskItem> tasks = [
    const TaskItem(
      id: 101,
      title: 'Review Clean Architecture layers',
      isDone: true,
      notes:
          'Ensure data sources and repositories are injected via keepAlive providers.',
    ),
    const TaskItem(
      id: 102,
      title: 'Build derived stats with .select()',
      isDone: false,
      notes:
          'Avoid rebuilding the task list whenever the focus timer ticks.',
    ),
    const TaskItem(
      id: 103,
      title: 'Test autoDispose on timer hide',
      isDone: false,
      notes: 'Confirm ref.onDispose() cancels the stream/timer cleanly.',
    ),
  ];
  TaskFilter activeFilter = TaskFilter.all;
  TasksLoadStatus listStatus = TasksLoadStatus.data;

  // 3) Collapsible focus timer state
  bool isTimerVisible = true;
  int timerDurationSeconds = 15;
  int timerRemainingSeconds = 15;
  bool isTimerRunning = false;
  int? linkedTaskId = 102;
  Timer? _countdownTimer;

  // Toast callback wired by DayFlowWorkspaceScreen
  void Function(String message)? onShowToast;

  // ---------------------------------------------------------------------------
  // Derived Getters (mirrors Riverpod derived providers / .select())
  // ---------------------------------------------------------------------------

  int get totalTasksCount => tasks.length;
  int get doneTasksCount => tasks.where((task) => task.isDone).length;
  int get pendingTasksCount => totalTasksCount - doneTasksCount;

  List<TaskItem> get activeTasks =>
      tasks.where((task) => !task.isDone).toList();

  int? get validLinkedTaskId {
    final pending = activeTasks;
    if (pending.isEmpty) return null;
    if (linkedTaskId != null &&
        pending.any((task) => task.id == linkedTaskId)) {
      return linkedTaskId;
    }
    return pending.first.id;
  }

  List<TaskItem> get filteredTasks {
    return switch (activeFilter) {
      TaskFilter.all => tasks,
      TaskFilter.active => tasks.where((task) => !task.isDone).toList(),
      TaskFilter.done => tasks.where((task) => task.isDone).toList(),
    };
  }

  String get formattedTimerRemaining {
    final minutes = (timerRemainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (timerRemainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  void toggleTimerVisibility() {
    isTimerVisible = !isTimerVisible;
    if (!isTimerVisible) {
      stopTimer();
      onShowToast?.call('Timer hidden · autoDispose triggered');
    }
    notifyListeners();
  }

  void selectLinkedTask(int? taskId) {
    linkedTaskId = taskId;
    notifyListeners();
  }

  void setTimerPreset(int seconds) {
    stopTimer();
    timerDurationSeconds = seconds;
    timerRemainingSeconds = seconds;
    notifyListeners();
  }

  void toggleTimer() {
    if (isTimerRunning) {
      stopTimer();
      return;
    }
    if (timerRemainingSeconds <= 0) {
      timerRemainingSeconds = timerDurationSeconds;
    }
    isTimerRunning = true;
    notifyListeners();

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (timerRemainingSeconds > 1) {
        timerRemainingSeconds -= 1;
        notifyListeners();
      } else {
        timerRemainingSeconds = 0;
        _countdownTimer?.cancel();
        _countdownTimer = null;
        isTimerRunning = false;
        _onTimerFinished();
        notifyListeners();
      }
    });
  }

  void stopTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    if (isTimerRunning) {
      isTimerRunning = false;
      notifyListeners();
    }
  }

  void resetTimer() {
    stopTimer();
    timerRemainingSeconds = timerDurationSeconds;
    notifyListeners();
  }

  void _onTimerFinished() {
    final targetId = validLinkedTaskId;
    if (targetId != null) {
      final index = tasks.indexWhere((task) => task.id == targetId);
      if (index != -1 && !tasks[index].isDone) {
        final completedTask = tasks[index].copyWith(isDone: true);
        tasks = [...tasks]..[index] = completedTask;
        linkedTaskId = validLinkedTaskId;
        onShowToast?.call('Time\'s up! Completed "${completedTask.title}"');
        return;
      }
    }
    onShowToast?.call('Focus session complete!');
  }

  void addTask(String rawTitle) {
    final title = rawTitle.trim();
    if (title.isEmpty) return;

    final newTask = TaskItem(
      id: DateTime.now().millisecondsSinceEpoch % 10000,
      title: title,
      isDone: false,
      notes: 'Tap to edit details or add extra context for this task.',
    );
    tasks = [newTask, ...tasks];
    listStatus = TasksLoadStatus.data;
    linkedTaskId ??= newTask.id;
    onShowToast?.call('Task added');
    notifyListeners();
  }

  void toggleTaskDone(int taskId) {
    final index = tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return;

    final updatedTask = tasks[index].copyWith(isDone: !tasks[index].isDone);
    tasks = [...tasks]..[index] = updatedTask;
    linkedTaskId = validLinkedTaskId;
    onShowToast?.call(updatedTask.isDone ? 'Task completed' : 'Task reopened');
    notifyListeners();
  }

  void deleteTask(int taskId) {
    tasks = tasks.where((task) => task.id != taskId).toList();
    linkedTaskId = validLinkedTaskId;
    onShowToast?.call('Task deleted');
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    activeFilter = filter;
    notifyListeners();
  }

  Future<void> simulateAsyncReload({required bool shouldError}) async {
    listStatus = TasksLoadStatus.loading;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (shouldError) {
      listStatus = TasksLoadStatus.error;
      onShowToast?.call('Simulated error triggered');
    } else {
      listStatus = TasksLoadStatus.data;
      onShowToast?.call('Tasks refreshed');
    }
    notifyListeners();
  }

  Future<void> retryLoadTasks() {
    onShowToast?.call('Retrying request...');
    return simulateAsyncReload(shouldError: false);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}
