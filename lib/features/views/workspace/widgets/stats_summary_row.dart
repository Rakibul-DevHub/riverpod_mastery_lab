import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/core/providers/task_stats_provider.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/widgets/dayflow_card.dart';

/// Section 2: 3-column summary row using Derived Provider + `.select()`.
class StatsSummaryRow extends ConsumerWidget {
  const StatsSummaryRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.dayFlowColors;
    final doneCount = ref.watch(
      taskStatsProvider.select((stats) => stats.doneCount),
    );
    final pendingCount = ref.watch(
      taskStatsProvider.select((stats) => stats.pendingCount),
    );
    final totalCount = ref.watch(
      taskStatsProvider.select((stats) => stats.totalCount),
    );

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            count: doneCount,
            label: 'Done',
            countColor: colors.emeraldAccent,
          ),
        ),
        const Gap(10),
        Expanded(
          child: _StatTile(
            count: pendingCount,
            label: 'Pending',
            countColor: colors.indigoAccent,
          ),
        ),
        const Gap(10),
        Expanded(
          child: _StatTile(
            count: totalCount,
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
