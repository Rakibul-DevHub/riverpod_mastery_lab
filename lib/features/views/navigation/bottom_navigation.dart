import 'package:flutter/material.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.5),
            spreadRadius: 5,
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.monitor,
              label: 'Overview',
              isSelected: currentIndex == 0,
              hasBadge: false,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: Icons.check_circle_outline,
              label: 'Task',
              isSelected: currentIndex == 0,
              hasBadge: false,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: Icons.watch_later,
              label: 'Focus',
              isSelected: currentIndex == 0,
              hasBadge: false,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: Icons.settings,
              label: 'Settings',
              isSelected: currentIndex == 0,
              hasBadge: false,
              onTap: () => onTap(0),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool hasBadge;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.hasBadge,
    required this.onTap,
  });

  static const Color activeColor = Colors.deepPurple;
  static const Color inactiveColor = Colors.grey;

  @override
  Widget build(BuildContext context) {
    final setColor = isSelected ? activeColor : inactiveColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: setColor, size: 26),
                if (hasBadge)
                  Positioned(
                    right: -3,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.indigoAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: setColor, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
