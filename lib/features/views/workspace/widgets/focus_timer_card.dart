import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/core/providers/focus_timer_providers.dart';
import 'package:riverpod_mastery_lab/core/providers/task_list_providers.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/widgets/dayflow_card.dart';

/// Section 3: Collapsible Mini Focus Timer Card using StreamProvider.autoDispose.
class FocusTimerCard extends ConsumerWidget {
  const FocusTimerCard({super.key});

  static const _timerPresets = [
    (label: '15s demo', seconds: 15),
    (label: '5m', seconds: 300),
    (label: '25m', seconds: 1500),
  ];

  String _formatMMSS(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.dayFlowColors;
    final isVisible = ref.watch(timerVisibleProvider);
    final config = ref.watch(timerConfigProvider);

    return DayFlowCard(
      padding: EdgeInsets.zero,
      borderRadius: 24,
      child: Column(
        children: [
          // Header bar with status dot + Hide/Show toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: isVisible
                  ? Border(bottom: BorderSide(color: colors.cardBorder))
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: config.isRunning && isVisible
                            ? colors.emeraldAccent
                            : colors.mutedText.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Gap(8),
                    Text(
                      'FOCUS TIMER',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: colors.mutedText,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    if (isVisible && config.isRunning) {
                      ref.read(timerConfigProvider.notifier).reset();
                    }
                    ref.read(timerVisibleProvider.notifier).toggle();
                  },
                  child: Text(
                    isVisible ? 'Hide' : 'Show',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colors.indigoAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Collapsible Body (unmounted when hidden -> autoDispose triggers)
          if (isVisible)
            _FocusTimerBody(
              config: config,
              presets: _timerPresets,
              formatMMSS: _formatMMSS,
            ),
        ],
      ),
    );
  }
}

class _FocusTimerBody extends ConsumerWidget {
  const _FocusTimerBody({
    required this.config,
    required this.presets,
    required this.formatMMSS,
  });

  final FocusTimerConfig config;
  final List<({String label, int seconds})> presets;
  final String Function(int) formatMMSS;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.dayFlowColors;
    final remainingSeconds = ref.watch(focusTimerRemainingProvider).value ??
        config.pausedRemainingSeconds;

    final allTasks = ref.watch(taskListProvider).value ?? const [];
    final activeTasks = allTasks.where((task) => !task.isDone).toList();

    final selectedTaskId = activeTasks.isEmpty
        ? null
        : activeTasks.any((task) => task.id == config.linkedTaskId)
            ? config.linkedTaskId
            : activeTasks.first.id;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Task Link Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.subtleSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.cardBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                value: selectedTaskId,
                isExpanded: true,
                isDense: true,
                borderRadius: BorderRadius.circular(12),
                dropdownColor: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF1E293B)
                    : Colors.white,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: colors.mutedText,
                ),
                items: activeTasks.isEmpty
                    ? const [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(
                            'No active tasks to link',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ]
                    : activeTasks
                        .map(
                          (task) => DropdownMenuItem<int?>(
                            value: task.id,
                            child: Text(
                              'Focus on: ${task.title}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                onChanged: activeTasks.isEmpty
                    ? null
                    : (taskId) => ref
                        .read(timerConfigProvider.notifier)
                        .selectLinkedTask(taskId),
              ),
            ),
          ),
          const Gap(14),

          // Large MM:SS Countdown Display
          Text(
            formatMMSS(remainingSeconds),
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: colors.primaryText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Gap(8),

          // Preset Chips
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: presets.map((preset) {
              final isSelected = config.durationSeconds == preset.seconds;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: GestureDetector(
                  onTap: () => ref
                      .read(timerConfigProvider.notifier)
                      .setPreset(preset.seconds),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.indigoSoftBackground
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isSelected
                            ? colors.indigoAccent.withValues(alpha: 0.45)
                            : colors.cardBorder,
                      ),
                    ),
                    child: Text(
                      preset.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? colors.indigoAccent
                            : colors.mutedText,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const Gap(16),

          // Start / Pause + Reset Controls
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => ref
                      .read(timerConfigProvider.notifier)
                      .toggleRunning(currentRemainingSeconds: remainingSeconds),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryActionBackground,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    config.isRunning ? 'Pause' : 'Start',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Gap(8),
              TextButton(
                onPressed: () => ref.read(timerConfigProvider.notifier).reset(),
                style: TextButton.styleFrom(
                  backgroundColor: colors.subtleSurface,
                  foregroundColor: colors.mutedText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
