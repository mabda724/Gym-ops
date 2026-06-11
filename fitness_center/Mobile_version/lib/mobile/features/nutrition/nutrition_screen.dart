// ═══════════════════════════════════════════════════════════════
// Nutrition Screen — Daily Plan + Meals
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: user == null ? const SizedBox() : _NutritionBody(l10n: l10n, memberId: user.id),
      ),
    );
  }
}

class _NutritionBody extends ConsumerWidget {
  final AppLocalizations l10n;
  final String memberId;
  const _NutritionBody({required this.l10n, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(nutritionPlansProvider(memberId));
    return plansAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: MobileColors.primary)),
      error: (e, _) => Center(child: Text(e.toString(), style: GoogleFonts.inter(color: MobileColors.danger))),
      data: (plans) {
        if (plans.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant_rounded, color: MobileColors.darkText3, size: 48),
                const SizedBox(height: 16),
                Text(l10n.noNutritionPlan, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 14)),
              ],
            ),
          );
        }
        final plan = plans.first;
        return _PlanView(plan: plan, l10n: l10n);
      },
    );
  }
}

class _PlanView extends ConsumerWidget {
  final MobileNutritionPlan plan;
  final AppLocalizations l10n;
  const _PlanView({required this.plan, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealsAsync = ref.watch(nutritionMealsProvider(plan.id ?? ''));
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(l10n.nutrition, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          // Macro summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.title ?? l10n.dailyPlan, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MacroItem(label: l10n.calories, value: '${plan.dailyCalories ?? 0}', unit: 'kcal', color: MobileColors.primary),
                    _MacroItem(label: l10n.protein, value: '${plan.dailyProteinG?.toInt() ?? 0}', unit: 'g', color: MobileColors.danger),
                    _MacroItem(label: l10n.carbs, value: '${plan.dailyCarbsG?.toInt() ?? 0}', unit: 'g', color: MobileColors.info),
                    _MacroItem(label: l10n.fats, value: '${plan.dailyFatG?.toInt() ?? 0}', unit: 'g', color: MobileColors.warning),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.nutrition, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          mealsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: MobileColors.primary)),
            error: (e, _) => Text('Error', style: GoogleFonts.inter(color: MobileColors.danger)),
            data: (meals) {
              if (meals.isEmpty) return Text(l10n.noData, style: GoogleFonts.inter(color: MobileColors.darkText3));
              return Column(
                children: meals.map((m) => _MealCard(meal: m, l10n: l10n)).toList(),
              );
            },
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label, value, unit;
  final Color color;
  const _MacroItem({required this.label, required this.value, required this.unit, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.inter(color: color, fontSize: 20, fontWeight: FontWeight.w700)),
        Text(unit, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 11)),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 11)),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  final MobileNutritionMeal meal;
  final AppLocalizations l10n;
  const _MealCard({required this.meal, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: MobileColors.primary.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(_mealIcon(meal.notes), color: MobileColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.mealName ?? '', style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w500)),
                if (meal.notes != null) Text(meal.notes!, style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12)),
              ],
            ),
          ),
          Text('${meal.calories ?? 0} kcal', style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  IconData _mealIcon(String? type) {
    switch (type) {
      case 'breakfast': return Icons.wb_sunny_rounded;
      case 'lunch': return Icons.wb_cloudy_rounded;
      case 'dinner': return Icons.nightlight_round;
      case 'snack': return Icons.cookie_rounded;
      default: return Icons.restaurant_rounded;
    }
  }
}
