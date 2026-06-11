import 'package:flutter/material.dart';
import 'premium_dashboard_theme.dart';
import 'premium_glass_widgets.dart';

class PremiumTopNav extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onNotificationTap;
  final bool hasNotification;

  const PremiumTopNav({
    super.key,
    this.onMenuTap,
    this.onNotificationTap,
    this.hasNotification = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hamburger Menu
          GestureDetector(
            onTap: onMenuTap,
            child: GlassCard(
              borderRadius: 16,
              padding: const EdgeInsets.all(12),
              child: Icon(
                Icons.menu,
                color: PremiumDashboardColors.textPrimary,
                size: 24,
              ),
            ),
          ),
          // Notification Button
          GestureDetector(
            onTap: onNotificationTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                children: [
                  GlassCard(
                    borderRadius: 24,
                    padding: EdgeInsets.zero,
                    child: Icon(
                      Icons.notifications_outlined,
                      color: PremiumDashboardColors.textPrimary,
                      size: 24,
                    ),
                  ),
                  if (hasNotification)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: PremiumDashboardColors.notificationDot,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PremiumDashboardColors.bgGradientStart,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumGreeting extends StatelessWidget {
  final String userName;
  final String subtitle;

  const PremiumGreeting({
    super.key,
    required this.userName,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'Hello, $userName 👋',
            style: PremiumDashboardTextStyles.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: PremiumDashboardTextStyles.subtitleMedium),
        ],
      ),
    );
  }
}
