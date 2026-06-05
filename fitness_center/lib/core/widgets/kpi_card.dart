import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class KpiCard extends StatefulWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData? icon;
  final LinearGradient? gradient;

  const KpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    this.icon,
    this.gradient,
  });

  @override
  State<KpiCard> createState() => _KpiCardState();
}

class _KpiCardState extends State<KpiCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final grad = widget.gradient ?? LinearGradient(
      colors: [widget.color, widget.color.withValues(alpha: 0.7)],
      begin: Alignment.topLeft, end: Alignment.bottomRight,
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.easeOutQuart,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovering
                ? widget.color.withValues(alpha: 0.3)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: _hovering ? 1 : 0.5,
          ),
          boxShadow: _hovering
              ? AppColors.glowShadow(widget.color)
              : (isDark ? null : AppColors.lightShadowSm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: grad,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(widget.icon ?? Icons.trending_up_rounded, color: Colors.white, size: 16),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    widget.title.toUpperCase(),
                    style: GoogleFonts.inter(
                      color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              widget.value,
              style: GoogleFonts.inter(
                color: widget.color,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.subtitle,
              style: GoogleFonts.inter(
                color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
