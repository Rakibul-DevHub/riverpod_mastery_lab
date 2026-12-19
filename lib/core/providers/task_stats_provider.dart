import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_mastery_lab/core/providers/task_list_providers.dart';

@immutable
class TaskStats {
  const TaskStats({
    required this.doneCount,
    required this.pendingCount,
    required this.totalCount,
  });

  final int doneCount;
  final int pendingCount;
  final int totalCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskStats &&
          runtimeType == other.runtimeType &&
          doneCount == other.doneCount &&
          pendingCount == other.pendingCount &&
          totalCount == other.totalCount;

  @override
  int get hashCode =>
      doneCount.hashCode ^ pendingCount.hashCode ^ totalCount.hashCode;
}

/// Section 2: Derived Provider computing Done / Pending / Total counts.
///
/// Widgets read individual fields using `.select(...)` so each stat tile
/// only rebuilds when its specific count changes.
final taskStatsProvider = Provider<TaskStats>((ref) {
  final tasks = ref.watch(taskListProvider).value ?? const [];
  final doneCount = tasks.where((task) => task.isDone).length;
  final totalCount = tasks.length;
  final pendingCount = totalCount - doneCount;

  return TaskStats(
    doneCount: doneCount,
    pendingCount: pendingCount,
    totalCount: totalCount,
  );
});
