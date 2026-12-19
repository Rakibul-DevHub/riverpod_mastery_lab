import 'package:flutter/material.dart';

/// Semantic color tokens for the DayFlow single-screen workspace.
///
/// Accessed cleanly in any widget via `context.dayFlowColors`.
@immutable
class DayFlowColors extends ThemeExtension<DayFlowColors> {
  const DayFlowColors({
    required this.primaryActionBackground,
    required this.indigoAccent,
    required this.indigoSoftBackground,
    required this.emeraldAccent,
    required this.emeraldSoftBackground,
    required this.roseAccent,
    required this.roseSoftBackground,
    required this.cardBackground,
    required this.cardBorder,
    required this.subtleSurface,
    required this.mutedText,
    required this.primaryText,
  });

  final Color primaryActionBackground;
  final Color indigoAccent;
  final Color indigoSoftBackground;
  final Color emeraldAccent;
  final Color emeraldSoftBackground;
  final Color roseAccent;
  final Color roseSoftBackground;
  final Color cardBackground;
  final Color cardBorder;
  final Color subtleSurface;
  final Color mutedText;
  final Color primaryText;

  static DayFlowColors fromBrightness(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return DayFlowColors(
      primaryActionBackground:
          isDark ? const Color(0xFF6366F1) : const Color(0xFF0F172A),
      indigoAccent:
          isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5),
      indigoSoftBackground:
          isDark ? const Color(0x336366F1) : const Color(0xFFEEF2FF),
      emeraldAccent:
          isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
      emeraldSoftBackground:
          isDark ? const Color(0x2610B981) : const Color(0xFFECFDF5),
      roseAccent: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
      roseSoftBackground:
          isDark ? const Color(0x1AF43F5E) : const Color(0xFFFFF1F2),
      cardBackground: isDark ? const Color(0xCC1E293B) : Colors.white,
      cardBorder:
          isDark ? const Color(0xB3334155) : const Color(0xB3E2E8F0),
      subtleSurface:
          isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      mutedText: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      primaryText: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A),
    );
  }

  @override
  DayFlowColors copyWith({
    Color? primaryActionBackground,
    Color? indigoAccent,
    Color? indigoSoftBackground,
    Color? emeraldAccent,
    Color? emeraldSoftBackground,
    Color? roseAccent,
    Color? roseSoftBackground,
    Color? cardBackground,
    Color? cardBorder,
    Color? subtleSurface,
    Color? mutedText,
    Color? primaryText,
  }) {
    return DayFlowColors(
      primaryActionBackground:
          primaryActionBackground ?? this.primaryActionBackground,
      indigoAccent: indigoAccent ?? this.indigoAccent,
      indigoSoftBackground: indigoSoftBackground ?? this.indigoSoftBackground,
      emeraldAccent: emeraldAccent ?? this.emeraldAccent,
      emeraldSoftBackground:
          emeraldSoftBackground ?? this.emeraldSoftBackground,
      roseAccent: roseAccent ?? this.roseAccent,
      roseSoftBackground: roseSoftBackground ?? this.roseSoftBackground,
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      mutedText: mutedText ?? this.mutedText,
      primaryText: primaryText ?? this.primaryText,
    );
  }

  @override
  DayFlowColors lerp(ThemeExtension<DayFlowColors>? other, double t) {
    if (other is! DayFlowColors) return this;
    return DayFlowColors(
      primaryActionBackground: Color.lerp(
        primaryActionBackground,
        other.primaryActionBackground,
        t,
      )!,
      indigoAccent: Color.lerp(indigoAccent, other.indigoAccent, t)!,
      indigoSoftBackground: Color.lerp(
        indigoSoftBackground,
        other.indigoSoftBackground,
        t,
      )!,
      emeraldAccent: Color.lerp(emeraldAccent, other.emeraldAccent, t)!,
      emeraldSoftBackground: Color.lerp(
        emeraldSoftBackground,
        other.emeraldSoftBackground,
        t,
      )!,
      roseAccent: Color.lerp(roseAccent, other.roseAccent, t)!,
      roseSoftBackground: Color.lerp(
        roseSoftBackground,
        other.roseSoftBackground,
        t,
      )!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
    );
  }
}

extension DayFlowThemeContext on BuildContext {
  DayFlowColors get dayFlowColors => Theme.of(this).extension<DayFlowColors>()!;
}

ThemeData buildDayFlowTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final colors = DayFlowColors.fromBrightness(brightness);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor:
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.indigoAccent,
      brightness: brightness,
      primary: colors.indigoAccent,
    ),
    extensions: [colors],
  );
}
