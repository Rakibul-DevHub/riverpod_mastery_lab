import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/core/state/dayflow_controller.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/widgets/dayflow_card.dart';

/// 3-column summary row showing Done, Pending, and Total task counts.
class StatsSummaryRow extends StatelessWidget {
  const StatsSummaryRow({super.key, required this.controller});

  final DayFlowController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.dayFlowColors;

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            count: controller.doneTasksCount,
            label: 'Done',
            countColor: colors.emeraldAccent,
          ),
        ),
        const Gap(10),
        Expanded(
          child: _StatTile(
            count: controller.pendingTasksCount,
            label: 'Pending',
            countColor: colors.indigoAccent,
          ),
        ),
        const Gap(10),
        Expanded(
          child: _StatTile(
            count: controller.totalTasksCount,
            label: 'Total',
            countColor: colors.primaryText,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.count,
    required this.label,
    required this.countColor,
  });

  final int count;
  final String label;
  final Color countColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.dayFlowColors;

    return DayFlowCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      borderRadius: 16,
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: countColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Gap(2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: colors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
