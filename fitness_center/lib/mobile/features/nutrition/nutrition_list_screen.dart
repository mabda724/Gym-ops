// ═══════════════════════════════════════════════════════════════
// Nutrition Plans List + Detail
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class NutritionListScreen extends ConsumerWidget {
  const NutritionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const Scaffold(body: MobileLoading());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('البرنامج الغذائي',
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('متابعة وجباتك وسعراتك الحرارية',
                      style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                ],
              ),
            ),
          ),

          if (user.isTrainee) ...[
            SliverToBoxAdapter(child: _activePlanSummary(context, ref, user.id)),
          ],

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(user.isTrainee ? 'كل الخطط' : 'الخطط التي أنشأتها',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),

          _plansList(context, ref, user.id, isDark),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _activePlanSummary(BuildContext context, WidgetRef ref, String userId) {
    final planAsync = ref.watch(activeNutritionPlanProvider(userId));
    return planAsync.when(
      data: (plan) {
        if (plan == null) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MobileColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MobileColors.accent.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: MobileColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.restaurant_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('لا يوجد برنامج غذائي',
                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('اطلب من مدربك وضع خطة غذائية',
                            style: GoogleFonts.inter(fontSize: 12, color: MobileColors.accent)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NutritionDetailScreen(planId: plan.id)),
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(plan.title,
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (plan.dailyCalories != null) _nutriStat('سعرة', '${plan.dailyCalories}', Colors.white),
                      if (plan.proteinG != null) _nutriStat('بروتين', '${plan.proteinG}جم', Colors.white),
                      if (plan.carbsG != null) _nutriStat('كاربوهيدرات', '${plan.carbsG}جم', Colors.white),
                      if (plan.fatsG != null) _nutriStat('دهون', '${plan.fatsG}جم', Colors.white),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _nutriStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: GoogleFonts.inter(color: color, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.inter(color: color.withValues(alpha: 0.85), fontSize: 10)),
        ],
      ),
    );
  }

  Widget _plansList(BuildContext context, WidgetRef ref, String userId, bool isDark) {
    final plansAsync = ref.watch(nutritionPlansProvider(userId));
    return plansAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return SliverToBoxAdapter(
            child: MobileEmptyState(
              icon: Icons.restaurant_outlined,
              title: 'لا توجد خطط غذائية',
              subtitle: ref.read(mobileAuthProvider)?.isTrainee == true
                  ? 'اطلب من مدربك خطة'
                  : 'أنشئ خطة لمتدربيك',
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = list[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NutritionDetailScreen(planId: p.id)),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? MobileColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: MobileColors.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.restaurant_rounded, color: MobileColors.accent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            if (p.dailyCalories != null)
                              Text('${p.dailyCalories} سعرة/يوم',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                                  )),
                          ],
                        ),
                      ),
                      if (p.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: MobileColors.success.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('نشطة',
                              style: GoogleFonts.inter(color: MobileColors.success, fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: MobileLoading()),
      error: (e, _) => SliverToBoxAdapter(child: MobileErrorView(message: e.toString())),
    );
  }
}

class NutritionDetailScreen extends ConsumerWidget {
  final String planId;
  const NutritionDetailScreen({super.key, required this.planId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planFuture = ref.read(mobileServiceProvider).getNutritionPlan(planId);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: MobileAppBar(title: 'تفاصيل الخطة', showGradient: true, onBack: () => Navigator.pop(context)),
      body: FutureBuilder<NutritionPlan?>(
        future: planFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const MobileLoading();
          final plan = snap.data;
          if (plan == null) return const MobileErrorView(message: 'الخطة غير موجودة');
          final mealsAsync = ref.watch(nutritionMealsProvider(planId));
          return Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title,
                        style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (plan.dailyCalories != null) _macro('سعرة', '${plan.dailyCalories}', Colors.white),
                        if (plan.proteinG != null) _macro('بروتين', '${plan.proteinG}جم', Colors.white),
                        if (plan.carbsG != null) _macro('كارب', '${plan.carbsG}جم', Colors.white),
                        if (plan.fatsG != null) _macro('دهون', '${plan.fatsG}جم', Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: mealsAsync.when(
                  data: (meals) {
                    if (meals.isEmpty) {
                      return const MobileEmptyState(icon: Icons.no_meals_rounded, title: 'لا توجد وجبات');
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: meals.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final m = meals[i];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark ? MobileColors.darkSurface : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36, height: 36,
                                    decoration: BoxDecoration(
                                      color: _mealColor(m.mealType).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(_mealIcon(m.mealType), color: _mealColor(m.mealType), size: 18),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(m.name, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                                        Text(_mealLabel(m.mealType),
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                                            )),
                                      ],
                                    ),
                                  ),
                                  if (m.calories != null)
                                    Text('${m.calories} سعرة',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: MobileColors.accent,
                                        )),
                                ],
                              ),
                              if (m.description != null && m.description!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(m.description!,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                                      height: 1.5,
                                    )),
                              ],
                              if (m.ingredients.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6, runSpacing: 6,
                                  children: m.ingredients
                                      .map((ing) => Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: MobileColors.primary.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(ing,
                                                style: GoogleFonts.inter(
                                                    color: MobileColors.primary, fontSize: 11, fontWeight: FontWeight.w600)),
                                          ))
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const MobileLoading(),
                  error: (e, _) => MobileErrorView(message: e.toString()),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _macro(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: GoogleFonts.inter(color: color, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.inter(color: color.withValues(alpha: 0.85), fontSize: 11)),
        ],
      ),
    );
  }

  Color _mealColor(String? type) {
    switch (type) {
      case 'breakfast':
        return MobileColors.accent;
      case 'lunch':
        return MobileColors.primary;
      case 'dinner':
        return MobileColors.purple;
      case 'snack':
        return MobileColors.info;
      default:
        return MobileColors.primary;
    }
  }

  IconData _mealIcon(String? type) {
    switch (type) {
      case 'breakfast':
        return Icons.wb_sunny_rounded;
      case 'lunch':
        return Icons.lunch_dining_rounded;
      case 'dinner':
        return Icons.dinner_dining_rounded;
      case 'snack':
        return Icons.cookie_rounded;
      default:
        return Icons.restaurant_rounded;
    }
  }

  String _mealLabel(String? type) {
    switch (type) {
      case 'breakfast':
        return 'الإفطار';
      case 'lunch':
        return 'الغداء';
      case 'dinner':
        return 'العشاء';
      case 'snack':
        return 'سناك';
      default:
        return 'وجبة';
    }
  }
}
