import 'package:flutter/material.dart';
import 'package:riverpod_mastery_lab/core/state/dayflow_controller.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';
import 'package:riverpod_mastery_lab/features/views/workspace/dayflow_workspace_screen.dart';

void main() {
  runApp(const DayFlowApp());
}

class DayFlowApp extends StatefulWidget {
  const DayFlowApp({super.key});

  @override
  State<DayFlowApp> createState() => _DayFlowAppState();
}

class _DayFlowAppState extends State<DayFlowApp> {
  final DayFlowController _controller = DayFlowController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'DayFlow',
          debugShowCheckedModeBanner: false,
          themeMode: _controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: buildDayFlowTheme(Brightness.light),
          darkTheme: buildDayFlowTheme(Brightness.dark),
          home: DayFlowWorkspaceScreen(controller: _controller),
        );
      },
    );
  }
}
