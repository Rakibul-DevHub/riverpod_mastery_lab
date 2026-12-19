import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/core/state/dayflow_controller.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/widgets/dayflow_card.dart';

/// Collapsible Focus Timer card with task linking, presets, and countdown controls.
class FocusTimerCard extends StatelessWidget {
  const FocusTimerCard({super.key, required this.controller});

  final DayFlowController controller;

  static const _timerPresets = [
    (label: '15s demo', seconds: 15),
    (label: '5m', seconds: 300),
    (label: '25m', seconds: 1500),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.dayFlowColors;
    final activeTasks = controller.activeTasks;
    final selectedTaskId = controller.validLinkedTaskId;

    return DayFlowCard(
      padding: EdgeInsets.zero,
      borderRadius: 24,
      child: Column(
        children: [
          // Header bar with status dot + Hide/Show toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: controller.isTimerVisible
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
                        color: controller.isTimerRunning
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
                  onTap: controller.toggleTimerVisibility,
                  child: Text(
                    controller.isTimerVisible ? 'Hide' : 'Show',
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

          // Collapsible Body
          if (controller.isTimerVisible)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Task Link Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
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
                        dropdownColor:
                            Theme.of(context).brightness == Brightness.dark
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
                            : controller.selectLinkedTask,
                      ),
                    ),
                  ),
                  const Gap(14),

                  // Large MM:SS Countdown Display
                  Text(
                    controller.formattedTimerRemaining,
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
                    children: _timerPresets.map((preset) {
                      final isSelected =
                          controller.timerDurationSeconds == preset.seconds;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: GestureDetector(
                          onTap: () => controller.setTimerPreset(preset.seconds),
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
                          onPressed: controller.toggleTimer,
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
                            controller.isTimerRunning ? 'Pause' : 'Start',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const Gap(8),
                      TextButton(
                        onPressed: controller.resetTimer,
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
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
