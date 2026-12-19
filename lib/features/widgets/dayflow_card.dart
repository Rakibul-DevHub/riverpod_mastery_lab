import 'package:flutter/material.dart';
import 'package:riverpod_mastery_lab/core/theme/dayflow_theme.dart';

/// Shared surface card matching the DayFlow minimalist card style.
class DayFlowCard extends StatelessWidget {
  const DayFlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 16,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.dayFlowColors;
    final radius = BorderRadius.circular(borderRadius);

    final container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.cardBackground,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? colors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return container;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: container,
      ),
    );
  }
}
