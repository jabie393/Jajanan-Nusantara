import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Floating white pill navigation bar switching between Home and Favorites.
class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _NavIconButton(
            icon: Icons.home_rounded,
            tooltip: 'Koleksi Jajanan',
            isSelected: currentIndex == 0,
            onTap: () => onTabSelected(0),
          ),
          const SizedBox(width: 24),
          _NavIconButton(
            icon: currentIndex == 1
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            tooltip: 'Favorit',
            isSelected: currentIndex == 1,
            onTap: () => onTabSelected(1),
          ),
        ],
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.tooltip,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 27,
            color: isSelected ? AppColors.primary : AppColors.navInactive,
          ),
        ),
      ),
    );
  }
}
