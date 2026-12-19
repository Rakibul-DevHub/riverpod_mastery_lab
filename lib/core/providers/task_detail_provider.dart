import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_mastery_lab/core/models/task_item.dart';
import 'package:riverpod_mastery_lab/core/providers/task_list_providers.dart';

/// Section 5: FutureProvider.family(taskId) for the Task Detail Bottom Sheet.
final taskDetailProvider =
    FutureProvider.family.autoDispose<TaskItem, int>((ref, taskId) async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final tasks = ref.watch(taskListProvider).value ?? const [];
      return tasks.firstWhere(
        (task) => task.id == taskId,
        orElse: () => throw StateError('Task #$taskId not found'),
      );
    });
