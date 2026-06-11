import 'dart:ui';
import 'package:flutter/material.dart';
import 'premium_dashboard_theme.dart';

class PremiumBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onIndexChange;

  const PremiumBottomNav({
    super.key,
    required this.currentIndex,
    required this.onIndexChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PremiumDashboardColors.glassOverlayLight,
            PremiumDashboardColors.glassOverlayMedium,
          ],
        ),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: PremiumDashboardColors.glassOverlayMedium,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                isSelected: currentIndex == 0,
                onTap: () => onIndexChange(0),
              ),
              _NavItem(
                icon: Icons.fitness_center_rounded,
                label: 'Workouts',
                isSelected: currentIndex == 1,
                onTap: () => onIndexChange(1),
              ),
              const SizedBox(width: 20),
              _NavItem(
                icon: Icons.restaurant_rounded,
                label: 'Nutrition',
                isSelected: currentIndex == 3,
                onTap: () => onIndexChange(3),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                isSelected: currentIndex == 4,
                onTap: () => onIndexChange(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? PremiumDashboardColors.purplePrimary
                  : PremiumDashboardColors.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? PremiumDashboardColors.purplePrimary
                    : PremiumDashboardColors.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FloatingAddButton extends StatelessWidget {
  final VoidCallback onTap;

  const FloatingAddButton({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: PremiumDashboardColors.purpleNeonGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: PremiumDashboardColors.purplePrimary.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }
}

class PremiumBottomNavWithFab extends StatelessWidget {
  final int currentIndex;
  final Function(int) onIndexChange;
  final VoidCallback onAddTap;

  const PremiumBottomNavWithFab({
    super.key,
    required this.currentIndex,
    required this.onIndexChange,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        PremiumBottomNav(
          currentIndex: currentIndex,
          onIndexChange: onIndexChange,
        ),
        Positioned(
          top: 8,
          child: FloatingAddButton(
            onTap: onAddTap,
          ),
        ),
      ],
    );
  }
}
