import 'dart:ui';
import 'package:flutter/material.dart';
import 'premium_dashboard_theme.dart';
import 'premium_glass_widgets.dart';
import 'premium_dashboard_models.dart';

class PremiumRecommendedSection extends StatelessWidget {
  final List<RecommendedItem> items;
  final Function(RecommendedItem)? onItemTap;
  final VoidCallback? onSeeAllTap;

  const PremiumRecommendedSection({
    super.key,
    required this.items,
    this.onItemTap,
    this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24).copyWith(top: 32),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recommended',
                style: PremiumDashboardTextStyles.cardTitle.copyWith(
                  fontSize: 22,
                ),
              ),
              GestureDetector(
                onTap: onSeeAllTap,
                child: Text(
                  'See All',
                  style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
                    color: PremiumDashboardColors.purplePrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Recommended Cards
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _RecommendedCard(
                item: item,
                onTap: () => onItemTap?.call(item),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  final RecommendedItem item;
  final VoidCallback? onTap;

  const _RecommendedCard({required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedFadeIn(
      delay: Duration(milliseconds: 100),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PremiumDashboardColors.glassOverlayLight,
                PremiumDashboardColors.glassOverlayMedium,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: PremiumDashboardColors.glassOverlayMedium,
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Image/Icon placeholder
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            item.accentColor.withOpacity(0.8),
                            item.accentColor.withOpacity(0.4),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        _getIconForItem(item),
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.title,
                            style: PremiumDashboardTextStyles.cardTitle
                                .copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.subtitle,
                            style: PremiumDashboardTextStyles.cardSubtitle
                                .copyWith(fontSize: 13),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          // Duration and Difficulty
                          Row(
                            children: [
                              _buildChip(
                                icon: Icons.access_time,
                                label: item.duration,
                                color: item.accentColor,
                              ),
                              const SizedBox(width: 8),
                              _buildChip(
                                icon: Icons.fitness_center,
                                label: item.difficulty,
                                color: item.accentColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Arrow
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: item.accentColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        color: item.accentColor,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForItem(RecommendedItem item) {
    if (item.title.toLowerCase().contains('workout')) {
      return Icons.fitness_center;
    } else if (item.title.toLowerCase().contains('yoga')) {
      return Icons.self_improvement;
    } else if (item.title.toLowerCase().contains('cardio')) {
      return Icons.directions_run;
    } else if (item.title.toLowerCase().contains('strength')) {
      return Icons.accessibility_new;
    }
    return Icons.sports_gymnastics;
  }

  Widget _buildChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
