import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../classes/classes_screen.dart';
import '../nutrition/nutrition_screen.dart';
import '../progress/progress_screen.dart';
import '../shop/shop_screen.dart';
import 'premium_dashboard_models.dart';
import 'premium_dashboard_theme.dart';
import 'premium_features_section.dart';
import 'premium_goal_card.dart';
import 'premium_hero_banner.dart';
import 'premium_recommended_section.dart';
import 'premium_top_nav.dart';

class PremiumDashboardScreen extends ConsumerStatefulWidget {
  const PremiumDashboardScreen({super.key});

  @override
  ConsumerState<PremiumDashboardScreen> createState() =>
      _PremiumDashboardScreenState();
}

class _PremiumDashboardScreenState extends ConsumerState<PremiumDashboardScreen> {
  static const _assetPool = [
    'assets/images/gym_workout_1.jpg',
    'assets/images/trainer_session.jpg',
    'assets/images/group_fitness.jpg',
    'assets/images/gym_equipment.jpg',
  ];

  static const _accentPool = [
    PremiumDashboardColors.purplePrimary,
    PremiumDashboardColors.tealPrimary,
    PremiumDashboardColors.orangeAccent,
    PremiumDashboardColors.blueAccent,
  ];

  Future<void> _refresh() async {
    HapticHelper.light();
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(scheduleSessionsProvider);
    ref.invalidate(trainingTypesProvider);
    if (ref.read(mobileAuthProvider)?.customerId != null) {
      ref.invalidate(
        analyticsSummaryProvider(ref.read(mobileAuthProvider)!.customerId),
      );
      ref.invalidate(
        unreadNotificationCountProvider(ref.read(mobileAuthProvider)!.id),
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  void _openDrawer() {
    final key = ref.read(mobileShellScaffoldKeyProvider);
    key?.currentState?.openDrawer();
  }

  List<FeatureModel> _buildFeatures(AppLocalizations l10n) => [
    FeatureModel(
      title: l10n.statistics,
      subtitle: 'Track your progress',
      icon: Icons.bar_chart_rounded,
      color: PremiumDashboardColors.purplePrimary,
      route: 'statistics',
    ),
    FeatureModel(
      title: l10n.workouts,
      subtitle: 'Custom routines',
      icon: Icons.fitness_center_rounded,
      color: PremiumDashboardColors.tealPrimary,
      route: 'workouts',
    ),
    FeatureModel(
      title: 'Nutrition',
      subtitle: 'Meal plans',
      icon: Icons.restaurant_rounded,
      color: PremiumDashboardColors.orangeAccent,
      route: 'nutrition',
    ),
    FeatureModel(
      title: 'Classes',
      subtitle: 'Book group sessions',
      icon: Icons.people_rounded,
      color: PremiumDashboardColors.blueAccent,
      route: 'classes',
    ),
  ];

  void _navigateFeature(FeatureModel feature) {
    HapticHelper.light();
    final screen = switch (feature.route) {
      'nutrition' => const NutritionScreen(),
      'classes' => const ClassesScreen(),
      'statistics' => const ProgressScreen(),
      _ => const ShopScreen(),
    };
    Navigator.push(context, MobilePageRoute(child: screen));
  }

  GoalModel _buildGoal(Map<String, double> summary, AppLocalizations l10n) {
    final calories = summary['calories_burned']?.round() ?? 0;
    const target = 3000;
    final progress = target > 0 ? (calories / target).clamp(0.0, 1.0) : 0.0;

    return GoalModel(
      title: "Today's Goal",
      current: calories,
      target: target,
      unit: 'Cal',
      progress: progress,
      motivationalText: progress >= 0.8
          ? "You're crushing it today!"
          : l10n.welcomeFitnessJourney,
    );
  }

  List<RecommendedItem> _mapTrainingTypes(List<MobileTrainingType> types) {
    if (types.isEmpty) return [];

    return types.take(3).toList().asMap().entries.map((entry) {
      final index = entry.key;
      final type = entry.value;
      return RecommendedItem(
        title: type.name,
        subtitle: type.description ?? type.category ?? 'Training session',
        imagePath: _assetPool[index % _assetPool.length],
        duration: type.durationMinutes != null
            ? '${type.durationMinutes} min'
            : '45 min',
        difficulty: type.category ?? 'All levels',
        accentColor: _accentPool[index % _accentPool.length],
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);
    final trainingAsync = ref.watch(trainingTypesProvider);
    final unreadAsync = user == null
        ? const AsyncValue<int>.data(0)
        : ref.watch(unreadNotificationCountProvider(user.id));
    final analyticsAsync = user == null
        ? const AsyncValue<Map<String, double>>.data({})
        : ref.watch(analyticsSummaryProvider(user.customerId));

    final recommended = trainingAsync.maybeWhen(
      data: _mapTrainingTypes,
      orElse: () => <RecommendedItem>[],
    );

    final goal = analyticsAsync.maybeWhen(
      data: (summary) => _buildGoal(summary, l10n),
      orElse: () => GoalModel(
        title: "Today's Goal",
        current: 0,
        target: 3000,
        unit: 'Cal',
        progress: 0,
        motivationalText: l10n.welcomeFitnessJourney,
      ),
    );

    final hasNotifications = unreadAsync.maybeWhen(
      data: (count) => count > 0,
      orElse: () => false,
    );

    return RefreshIndicator(
      onRefresh: _refresh,
      color: PremiumDashboardColors.purplePrimary,
      backgroundColor: PremiumDashboardColors.bgGradientStart,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PremiumTopNav(
              onMenuTap: _openDrawer,
              onNotificationTap: () {
                HapticHelper.light();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      hasNotifications
                          ? 'You have unread notifications'
                          : 'No new notifications',
                    ),
                  ),
                );
              },
              hasNotification: hasNotifications,
            ),
            PremiumGreeting(
              userName: user?.firstName ?? l10n.member,
              subtitle: statsAsync.maybeWhen(
                data: (stats) =>
                    '${stats['sessions'] ?? 0} sessions · ${stats['trainingTypes'] ?? 0} workouts available',
                orElse: () => 'Ready to achieve your goals today?',
              ),
            ),
            PremiumHeroBanner(
              onGetStartedTap: () {
                HapticHelper.medium();
                Navigator.push(
                  context,
                  MobilePageRoute(child: const ClassesScreen()),
                );
              },
            ),
            PremiumFeaturesSection(
              features: _buildFeatures(l10n),
              onSeeAllTap: () {
                Navigator.push(
                  context,
                  MobilePageRoute(child: const ShopScreen()),
                );
              },
              onFeatureTap: _navigateFeature,
            ),
            PremiumGoalCard(
              goal: goal,
              onTap: () {
                Navigator.push(
                  context,
                  MobilePageRoute(child: const ProgressScreen()),
                );
              },
            ),
            if (trainingAsync.isLoading && recommended.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              )
            else if (recommended.isNotEmpty)
              PremiumRecommendedSection(
                items: recommended,
                onSeeAllTap: () {
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const ClassesScreen()),
                  );
                },
                onItemTap: (_) {
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const ClassesScreen()),
                  );
                },
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Text(
                  'No recommended workouts yet. Pull to refresh.',
                  style: PremiumDashboardTextStyles.subtitleMedium,
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
