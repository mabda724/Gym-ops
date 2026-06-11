// ═══════════════════════════════════════════════════════════════
// Workouts Explorer — Real data from training_types table
// Upgraded with staggered animations and tap feedback
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({super.key});
  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> {
  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(trainingCategoriesProvider);
    final typesAsync = ref.watch(trainingTypesProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.homeTraining,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Category pills — from training_categories
            SizedBox(
              height: 44,
              child: categoriesAsync.when(
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
                data: (cats) => ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _CategoryPill(
                      label: 'All',
                      icon: Icons.fitness_center_rounded,
                      isActive: _selectedCategory == 'all',
                      onTap: () {
                        HapticHelper.medium();
                        setState(() => _selectedCategory = 'all');
                      },
                    ),
                    const SizedBox(width: 12),
                    ...cats.map(
                      (cat) => Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: _CategoryPill(
                          label: cat.name,
                          icon: _categoryIcon(cat.name),
                          isActive: _selectedCategory == cat.name,
                          onTap: () {
                            HapticHelper.medium();
                            setState(() => _selectedCategory = cat.name);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Scrollable workout sections — from real training_types
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  ref.invalidate(trainingTypesProvider);
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: MobileColors.primary,
                backgroundColor: MobileColors.darkSurface,
                child: typesAsync.when(
                  loading: () => ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: 3,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 32),
                      child: SkeletonCard(height: 200),
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error loading workouts',
                      style: GoogleFonts.inter(color: MobileColors.darkText3),
                    ),
                  ),
                  data: (types) {
                    if (types.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.fitness_center_rounded,
                              color: MobileColors.darkText3,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No workouts available',
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Filter by category if selected
                    final filtered = _selectedCategory == 'all'
                        ? types
                        : types
                              .where(
                                (t) =>
                                    t.category?.toLowerCase() ==
                                    _selectedCategory.toLowerCase(),
                              )
                              .toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              color: MobileColors.darkText3,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No workouts in this category',
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Group by category
                    final grouped = <String, List<MobileTrainingType>>{};
                    for (final t in filtered) {
                      final cat = t.category ?? 'Other';
                      grouped.putIfAbsent(cat, () => []).add(t);
                    }

                    return ListView(
                      padding: const EdgeInsets.only(bottom: 100),
                      children: grouped.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 32),
                          child: _WorkoutSection(
                            title: entry.key,
                            seeAll: l10n.seeAll,
                            cards: entry.value.map((t) {
                              final colors = _cardColors(entry.key);
                              return _WorkoutCardData(
                                title: t.name,
                                subtitle: '${t.durationMinutes ?? 45} min',
                                color: colors,
                              );
                            }).toList(),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('bodybuilding') || lower.contains('strength'))
      return Icons.bolt_rounded;
    if (lower.contains('yoga') || lower.contains('pilates'))
      return Icons.self_improvement_rounded;
    if (lower.contains('crossfit')) return Icons.sports_mma_rounded;
    if (lower.contains('powerlifting')) return Icons.fitness_center_rounded;
    if (lower.contains('fitness')) return Icons.favorite_rounded;
    return Icons.fitness_center_rounded;
  }

  Color _cardColors(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('bodybuilding') || lower.contains('strength'))
      return const Color(0xFF1A3A1A);
    if (lower.contains('yoga') || lower.contains('pilates'))
      return const Color(0xFF1A2A3A);
    if (lower.contains('crossfit')) return const Color(0xFF3A2A1A);
    if (lower.contains('powerlifting')) return const Color(0xFF2A1A3A);
    return const Color(0xFF1A2A3A);
  }
}

// ─── Category Pill ─────────────────────────────────────────
class _CategoryPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final bool isIconOnly;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.label,
    required this.icon,
    this.isActive = false,
    this.isIconOnly = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isIconOnly) {
      return GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: MobileColors.darkSurface2,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: MobileColors.darkBorder),
          ),
          child: Icon(icon, color: MobileColors.darkText3, size: 20),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? MobileColors.primary : MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isActive ? MobileColors.primary : MobileColors.darkBorder,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: MobileColors.primary.withValues(alpha: 0.2),
                    blurRadius: 12,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive
                  ? const Color(0xFF051424)
                  : MobileColors.darkText3,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                color: isActive
                    ? const Color(0xFF051424)
                    : MobileColors.darkText3,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Workout Section ───────────────────────────────────────
class _WorkoutSection extends StatelessWidget {
  final String title;
  final String seeAll;
  final List<_WorkoutCardData> cards;

  const _WorkoutSection({
    required this.title,
    required this.seeAll,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                seeAll,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText3,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: cards.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, i) => StaggeredAnimation(
              index: i,
              totalItems: cards.length,
              delay: const Duration(milliseconds: 80),
              child: _WorkoutCard(data: cards[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkoutCardData {
  final String title;
  final String subtitle;
  final Color color;
  const _WorkoutCardData({
    required this.title,
    required this.subtitle,
    required this.color,
  });
}

// ─── Workout Card ──────────────────────────────────────────
class _WorkoutCard extends StatelessWidget {
  final _WorkoutCardData data;
  const _WorkoutCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return AnimatedTapCard(
      onTap: () {
        HapticHelper.medium();
      },
      child: Container(
        width: 256,
        height: 160,
        decoration: BoxDecoration(
          color: data.color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            // Gradient overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.4),
                    ],
                  ),
                ),
              ),
            ),
            // Content
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.title,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.subtitle,
                    style: GoogleFonts.inter(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
