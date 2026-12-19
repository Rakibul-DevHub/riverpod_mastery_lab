import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/core/state/dayflow_controller.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/widgets/focus_timer_card.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/widgets/stats_summary_row.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/widgets/task_list_section.dart';
import 'package:riverpod_mastery_lab/features/widgets/dayflow_card.dart';

/// Single-screen DayFlow workspace combining AppBar, Stats Summary,
/// Collapsible Focus Timer, Task List, and Bottom Toast notifications.
class DayFlowWorkspaceScreen extends StatefulWidget {
  const DayFlowWorkspaceScreen({super.key, required this.controller});

  final DayFlowController controller;

  @override
  State<DayFlowWorkspaceScreen> createState() => _DayFlowWorkspaceScreenState();
}

class _DayFlowWorkspaceScreenState extends State<DayFlowWorkspaceScreen> {
  String _toastMessage = '';
  bool _isToastVisible = false;
  Timer? _toastHideTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.onShowToast = _displayToast;
  }

  @override
  void dispose() {
    _toastHideTimer?.cancel();
    super.dispose();
  }

  void _displayToast(String message) {
    _toastHideTimer?.cancel();
    setState(() {
      _toastMessage = message;
      _isToastVisible = true;
    });
    _toastHideTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      setState(() => _isToastVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colors = context.dayFlowColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // 1) App Bar with Title + Theme Toggle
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
                          const Text(
                            'DayFlow',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const Gap(2),
                          Text(
                            'Today · Single-screen workspace',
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
                        onTap: controller.toggleTheme,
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
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
                    children: [
                      // 2) Live Stats Row
                      StatsSummaryRow(controller: controller),
                      const Gap(20),

                      // 3) Collapsible Focus Timer Card
                      FocusTimerCard(controller: controller),
                      const Gap(20),

                      // 4) Inline Task List Section
                      TaskListSection(controller: controller),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 5) Bottom Floating Toast Notification
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: IgnorePointer(
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                offset: _isToastVisible ? Offset.zero : const Offset(0, 1.4),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 260),
                  opacity: _isToastVisible ? 1.0 : 0.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFFF1F5F9)
                          : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x2E000000),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Text(
                      _toastMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? const Color(0xFF0F172A) : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
