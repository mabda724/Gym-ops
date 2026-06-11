import 'package:flutter/material.dart';
import 'premium_dashboard_theme.dart';
import 'premium_glass_widgets.dart';
import 'premium_dashboard_models.dart';

class PremiumFeaturesSection extends StatelessWidget {
  final List<FeatureModel> features;
  final VoidCallback? onSeeAllTap;
  final Function(FeatureModel)? onFeatureTap;

  const PremiumFeaturesSection({
    super.key,
    required this.features,
    this.onSeeAllTap,
    this.onFeatureTap,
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
                'Features',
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
          // Horizontal Scroll Cards
          SizedBox(
            height: 210,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: features.length,
              itemBuilder: (context, index) {
                final feature = features[index];
                return Padding(
                  padding: EdgeInsets.only(
                    right: index < features.length - 1 ? 16 : 0,
                  ),
                  child: _FeatureCard(
                    feature: feature,
                    onTap: () => onFeatureTap?.call(feature),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final FeatureModel feature;
  final VoidCallback? onTap;

  const _FeatureCard({
    required this.feature,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedFadeIn(
      delay: Duration(milliseconds: 100 * (feature.title.length % 4)),
      child: GlassCard(
        width: 170,
        height: 210,
        borderRadius: 28,
        padding: const EdgeInsets.all(20),
        onTap: onTap,
        border: Border.all(
          color: feature.color.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: feature.color.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon Container
            GlowingIconContainer(
              icon: feature.icon,
              color: feature.color,
              size: 52,
            ),
            // Title and Subtitle
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: PremiumDashboardTextStyles.cardTitle.copyWith(
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  feature.subtitle,
                  style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            // Arrow Button
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: feature.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_forward_ios,
                color: feature.color,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
