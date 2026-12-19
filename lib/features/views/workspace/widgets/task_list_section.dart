import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/core/models/task_item.dart';
import 'package:riverpod_mastery_lab/core/state/dayflow_controller.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/widgets/dayflow_card.dart';

/// Inline Task List section: Load/Sim Error buttons, inline Quick Add input,
/// filter chips, loading/error/empty/data states, and slide-up detail sheet.
class TaskListSection extends StatefulWidget {
  const TaskListSection({super.key, required this.controller});

  final DayFlowController controller;

  @override
  State<TaskListSection> createState() => _TaskListSectionState();
}

class _TaskListSectionState extends State<TaskListSection> {
  final TextEditingController _newTaskController = TextEditingController();

  @override
  void dispose() {
    _newTaskController.dispose();
    super.dispose();
  }

  void _handleAddTask() {
    final text = _newTaskController.text.trim();
    if (text.isEmpty) return;
    widget.controller.addTask(text);
    _newTaskController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colors = context.dayFlowColors;
    final filteredTasks = controller.filteredTasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header: TASKS + Load / Sim Error buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TASKS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: colors.mutedText,
              ),
            ),
            Row(
              children: [
                _HeaderActionButton(
                  label: 'Load',
                  onTap: () =>
                      controller.simulateAsyncReload(shouldError: false),
                ),
                const Gap(6),
                _HeaderActionButton(
                  label: 'Sim Error',
                  onTap: () =>
                      controller.simulateAsyncReload(shouldError: true),
                ),
              ],
            ),
          ],
        ),
        const Gap(12),

        // Inline Quick Add Task Input + Add Button (no FAB!)
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newTaskController,
                onSubmitted: (_) => _handleAddTask(),
                decoration: InputDecoration(
                  hintText: 'Add a new task...',
                  hintStyle: TextStyle(fontSize: 14, color: colors.mutedText),
                  filled: true,
                  fillColor: colors.cardBackground,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: colors.indigoAccent,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const Gap(8),
            ElevatedButton(
              onPressed: _handleAddTask,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryActionBackground,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const Gap(12),

        // Filter Chips (All / Active / Done)
        Row(
          children: TaskFilter.values.map((filter) {
            final isSelected = controller.activeFilter == filter;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => controller.setFilter(filter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.primaryActionBackground
                        : colors.cardBackground,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isSelected
                          ? colors.primaryActionBackground
                          : colors.cardBorder,
                    ),
                  ),
                  child: Text(
                    filter.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : colors.mutedText,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const Gap(12),

        // Dynamic Task List States
        if (controller.listStatus == TasksLoadStatus.loading)
          ...List.generate(
            3,
            (_) => Container(
              height: 56,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: colors.subtleSurface,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          )
        else if (controller.listStatus == TasksLoadStatus.error)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.roseSoftBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colors.roseAccent.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Failed to load tasks (AsyncValue.error)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.roseAccent,
                  ),
                ),
                const Gap(10),
                ElevatedButton(
                  onPressed: controller.retryLoadTasks,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE11D48),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )
        else if (filteredTasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'No tasks in this view.',
                style: TextStyle(fontSize: 12, color: colors.mutedText),
              ),
            ),
          )
        else
          ...filteredTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DayFlowCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderRadius: 16,
                onTap: () => showTaskDetailBottomSheet(context, task),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => controller.toggleTaskDone(task.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: task.isDone
                              ? colors.emeraldAccent
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: task.isDone
                                ? colors.emeraldAccent
                                : colors.mutedText.withValues(alpha: 0.45),
                            width: 2,
                          ),
                        ),
                        child: task.isDone
                            ? const Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : null,
                          color: task.isDone
                              ? colors.mutedText
                              : colors.primaryText,
                        ),
                      ),
                    ),
                    const Gap(8),
                    GestureDetector(
                      onTap: () => controller.deleteTask(task.id),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: colors.mutedText.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.dayFlowColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: colors.mutedText,
          ),
        ),
      ),
    );
  }
}

/// Slide-up Task Detail Bottom Sheet matching the HTML modal.
Future<void> showTaskDetailBottomSheet(BuildContext context, TaskItem task) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final colors = sheetContext.dayFlowColors;
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;

      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: colors.mutedText.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.subtleSurface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'ID #${task.id}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colors.mutedText,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: task.isDone
                        ? colors.emeraldSoftBackground
                        : colors.indigoSoftBackground,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    task.isDone ? 'Completed' : 'Active',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: task.isDone
                          ? colors.emeraldAccent
                          : colors.indigoAccent,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(14),
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(8),
            Text(
              task.notes.isEmpty ? 'No notes provided.' : task.notes,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: colors.mutedText,
              ),
            ),
            const Gap(20),
            ElevatedButton(
              onPressed: () => Navigator.pop(sheetContext),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryActionBackground,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    },
  );
}
