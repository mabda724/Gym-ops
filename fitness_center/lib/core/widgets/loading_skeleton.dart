import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../config/cinematic_theme.dart';

class LoadingSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const LoadingSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF0F0F5);
    final highlightColor = isDark ? const Color(0xFF2A2A3E) : const Color(0xFFE8E8ED);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [baseColor, highlightColor, baseColor],
              stops: [
                (_controller.value - 0.3).clamp(0.0, 1.0),
                _controller.value,
                (_controller.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

class KpiCardSkeleton extends StatelessWidget {
  const KpiCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      height: 100,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LoadingSkeleton(width: 32, height: 32, borderRadius: BorderRadius.circular(8)),
              const SizedBox(width: 12),
              LoadingSkeleton(width: 80, height: 12),
            ],
          ),
          const SizedBox(height: 16),
          LoadingSkeleton(width: 100, height: 24),
          const SizedBox(height: 8),
          LoadingSkeleton(width: 140, height: 12),
        ],
      ),
    );
  }
}

class TableSkeleton extends StatelessWidget {
  final int rows;
  final int columns;

  const TableSkeleton({
    super.key,
    this.rows = 5,
    this.columns = 4,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(rows, (rowIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: List.generate(columns, (colIndex) {
                final widths = [100.0, 150.0, 120.0, 80.0, 100.0];
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: LoadingSkeleton(
                      width: widths[colIndex % widths.length],
                      height: 14,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}

class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadingSkeleton(
      width: double.infinity,
      height: 120,
      borderRadius: BorderRadius.circular(14),
    );
  }
}

class ScreenSkeleton extends StatelessWidget {
  final int kpiCount;
  final bool showTable;

  const ScreenSkeleton({super.key, this.kpiCount = 4, this.showTable = true});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? CinematicColors.cinematicBg : CinematicColors.cinematicLightBg,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LoadingSkeleton(width: 200, height: 28, borderRadius: BorderRadius.circular(8)),
            const SizedBox(height: 24),
            Row(
              children: List.generate(
                kpiCount,
                (i) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < kpiCount - 1 ? 12 : 0),
                    child: const KpiCardSkeleton(),
                  ),
                ),
              ),
            ),
            if (showTable) ...[
              const SizedBox(height: 24),
              Expanded(child: TableSkeleton(rows: 6, columns: 5)),
            ],
          ],
        ),
      ),
    );
  }
}
