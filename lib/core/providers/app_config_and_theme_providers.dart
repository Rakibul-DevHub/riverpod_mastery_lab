import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Immutable app configuration managed by [AppConfigNotifier].
class AppConfig {
  const AppConfig({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  AppConfig copyWith({String? title, String? subtitle}) {
    return AppConfig(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
    );
  }
}

/// Section 1: App configuration managed via StateNotifier + StateNotifierProvider.
/// (In Riverpod 3.x, StateNotifier & StateNotifierProvider live in `legacy.dart`.)
class AppConfigNotifier extends StateNotifier<AppConfig> {
  AppConfigNotifier()
      : super(
          const AppConfig(
            title: 'DayFlow',
            subtitle: 'Workspace',
          ),
        );

  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  void updateSubtitle(String subtitle) {
    state = state.copyWith(subtitle: subtitle);
  }
}

final appConfigProvider =
    StateNotifierProvider<AppConfigNotifier, AppConfig>((ref) {
      return AppConfigNotifier();
    });

/// Section 1: Theme mode Notifier (keepAlive by default on NotifierProvider).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
