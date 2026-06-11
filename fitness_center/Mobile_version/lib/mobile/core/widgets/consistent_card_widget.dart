// ═══════════════════════════════════════════════════════════════
// Consistent Card Widget
// Implements Pillar 4: Structural Category & Card Consistency
// Provides unified, color-coded cards with soft backgrounds
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import 'mobile_ui_utils.dart';

enum CardCategory {
  workout,
  nutrition,
  progress,
  shop,
  trainer,
  branch,
  service,
  other,
}

class ConsistentCardWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? description;
  final IconData? icon;
  final String? imageUrl;
  final CardCategory category;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool isActive;
  final double? height;

  const ConsistentCardWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.description,
    this.icon,
    this.imageUrl,
    this.category = CardCategory.other,
    this.onTap,
    this.trailing,
    this.isActive = false,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor();
    final categoryBackgroundColor = _getCategoryBackgroundColor();

    return AnimatedTapCard(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: categoryBackgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: isActive ? Border.all(color: categoryColor, width: 2) : null,
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: categoryColor.withValues(alpha: 0.2),
                    blurRadius: 12,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Icon or Image
            if (icon != null || imageUrl != null) ...[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: icon != null
                    ? Icon(icon, color: categoryColor, size: 24)
                    : (imageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.image_not_supported_rounded,
                                    color: categoryColor,
                                    size: 24,
                                  );
                                },
                              ),
                            )
                          : null),
              ),
              const SizedBox(width: 16),
            ],

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      description!,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            // Trailing widget
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ] else if (onTap != null) ...[
              const SizedBox(width: 12),
              Icon(
                Icons.chevron_right_rounded,
                color: MobileColors.darkText3,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (category) {
      case CardCategory.workout:
        return MobileColors.primary;
      case CardCategory.nutrition:
        return MobileColors.info;
      case CardCategory.progress:
        return MobileColors.success;
      case CardCategory.shop:
        return MobileColors.warning;
      case CardCategory.trainer:
        return MobileColors.danger;
      case CardCategory.branch:
        return const Color(0xFF8B5CF6);
      case CardCategory.service:
        return const Color(0xFFEC4899);
      case CardCategory.other:
        return MobileColors.darkText3;
    }
  }

  Color _getCategoryBackgroundColor() {
    switch (category) {
      case CardCategory.workout:
        return MobileColors.primary.withValues(alpha: 0.08);
      case CardCategory.nutrition:
        return MobileColors.info.withValues(alpha: 0.08);
      case CardCategory.progress:
        return MobileColors.success.withValues(alpha: 0.08);
      case CardCategory.shop:
        return MobileColors.warning.withValues(alpha: 0.08);
      case CardCategory.trainer:
        return MobileColors.danger.withValues(alpha: 0.08);
      case CardCategory.branch:
        return const Color(0xFF8B5CF6).withValues(alpha: 0.08);
      case CardCategory.service:
        return const Color(0xFFEC4899).withValues(alpha: 0.08);
      case CardCategory.other:
        return MobileColors.darkSurface2;
    }
  }
}

class CategoryGrid extends StatelessWidget {
  final List<ConsistentCardWidget> cards;
  final int crossAxisCount;
  final double spacing;

  const CategoryGrid({
    super.key,
    required this.cards,
    this.crossAxisCount = 2,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.2,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => cards[index],
    );
  }
}
