import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_mastery_lab/core/providers/app_config_and_theme_providers.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/dayflow_workspace_screen.dart';

void main() {
  runApp(const ProviderScope(child: DayFlowApp()));
}

class DayFlowApp extends ConsumerWidget {
  const DayFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'DayFlow',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildDayFlowTheme(Brightness.light),
      darkTheme: buildDayFlowTheme(Brightness.dark),
      home: const DayFlowWorkspaceScreen(),
    );
  }
}
