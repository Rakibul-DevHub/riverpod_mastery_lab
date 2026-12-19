import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/core/models/task_item.dart';
import 'package:riverpod_mastery_lab/core/providers/app_config_and_theme_providers.dart';
import 'package:riverpod_mastery_lab/core/providers/focus_timer_providers.dart';
import 'package:riverpod_mastery_lab/core/providers/task_list_providers.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/widgets/focus_timer_card.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/widgets/stats_summary_row.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/widgets/task_list_section.dart';
import 'package:riverpod_mastery_lab/features/widgets/dayflow_card.dart';

/// Single-screen DayFlow workspace wired section-by-section to Riverpod:
/// 1. App Bar -> Provider (config) + Notifier (keepAlive themeModeProvider)
/// 2. Stats Row -> Derived Provider + .select()
/// 3. Mini Focus Timer Card -> StreamProvider.autoDispose
/// 4. Filter Chips + Task List -> AsyncNotifier + AsyncValue.guard()
/// 5. Side effects (Timer hits 0 / Error / Hide) -> ref.listen() -> SnackBar
class DayFlowWorkspaceScreen extends ConsumerWidget {
  const DayFlowWorkspaceScreen({super.key});

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.dayFlowColors;
    final appConfig = ref.watch(appConfigProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    // Side effect 1: Error occurs in taskListProvider -> SnackBar
    ref.listen<AsyncValue<List<TaskItem>>>(taskListProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        _showSnackBar(context, 'Error loading tasks: ${next.error}');
      }
    });

    // Side effect 2: Timer hidden -> autoDispose feedback SnackBar
    ref.listen<bool>(timerVisibleProvider, (previous, isVisible) {
      if (previous == true && !isVisible) {
        _showSnackBar(context, 'Timer hidden · autoDispose triggered');
      }
    });

    // Side effect 3: Timer hits 0 -> mark linked task done + SnackBar
    ref.listen<AsyncValue<int>>(focusTimerRemainingProvider, (previous, next) {
      final prevVal = previous?.value;
      final nextVal = next.value;
      final config = ref.read(timerConfigProvider);

      if (config.isRunning && prevVal != null && prevVal > 0 && nextVal == 0) {
        ref.read(timerConfigProvider.notifier).stopAtZero();
        final tasks = ref.read(taskListProvider).value ?? const [];
        final linkedId = config.linkedTaskId;
        final matching = tasks.where((t) => t.id == linkedId && !t.isDone);

        if (matching.isNotEmpty) {
          final target = matching.first;
          ref.read(taskListProvider.notifier).markTaskDone(target.id);
          _showSnackBar(context, 'Time\'s up! Completed "${target.title}"');
        } else {
          _showSnackBar(context, 'Focus session complete!');
        }
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. App Bar (Provider config + keepAlive Notifier theme toggle)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.cardBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appConfig.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const Gap(2),
                      Text(
                        appConfig.subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.mutedText,
                        ),
                      ),
                    ],
                  ),
                  DayFlowCard(
                    padding: const EdgeInsets.all(8),
                    borderRadius: 12,
                    onTap: () => ref.read(themeModeProvider.notifier).toggle(),
                    child: Icon(
                      isDark
                          ? Icons.wb_sunny_outlined
                          : Icons.nightlight_round_outlined,
                      size: 18,
                      color: isDark
                          ? const Color(0xFFFBBF24)
                          : colors.mutedText,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Single-Screen Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: const [
                  // 2. Stats Row (Derived Provider + .select())
                  StatsSummaryRow(),
                  Gap(20),

                  // 3. Mini Focus Timer Card (StreamProvider.autoDispose)
                  FocusTimerCard(),
                  Gap(20),

                  // 4. Filter Chips + Task List (AsyncNotifier + AsyncValue.guard)
                  TaskListSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
