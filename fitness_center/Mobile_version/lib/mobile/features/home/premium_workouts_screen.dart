import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/widgets/async_state_widgets.dart';
import '../../core/widgets/mobile_ui_utils.dart' hide GlassCard;
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../workouts/trainee_workout_screen.dart';
import 'premium_dashboard_theme.dart';
import 'premium_glass_widgets.dart';

class PremiumWorkoutsScreen extends ConsumerWidget {
  const PremiumWorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final trainingAsync = ref.watch(trainingTypesProvider);
    final plansAsync = user == null
        ? const AsyncValue<List<MobileWorkoutPlan>>.data([])
        : ref.watch(workoutPlansProvider(user.customerId));

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          HapticHelper.light();
          ref.invalidate(trainingTypesProvider);
          if (user != null) {
            ref.invalidate(workoutPlansProvider(user.customerId));
          }
          await Future<void>.delayed(const Duration(milliseconds: 400));
        },
        color: PremiumDashboardColors.purplePrimary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text('Workouts', style: PremiumDashboardTextStyles.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Your personalized training plans',
                style: PremiumDashboardTextStyles.subtitleMedium,
              ),
              const SizedBox(height: 32),
              plansAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
                error: (e, _) => AsyncStateView<List<MobileWorkoutPlan>>(
                  value: plansAsync,
                  onRetry: () =>
                      ref.invalidate(workoutPlansProvider(user!.customerId)),
                  builder: (_) => const SizedBox.shrink(),
                ),
                data: (plans) {
                  if (plans.isEmpty) {
                    return _FeaturedFromCatalog(trainingAsync: trainingAsync);
                  }
                  final featured = plans.first;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlassCard(
                        borderRadius: 28,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 160,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    PremiumDashboardColors.purplePrimary
                                        .withValues(alpha: 0.3),
                                    PremiumDashboardColors.purpleSecondary
                                        .withValues(alpha: 0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.fitness_center_rounded,
                                      color: PremiumDashboardColors.purplePrimary,
                                      size: 64,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      featured.name,
                                      style: GoogleFonts.spaceGrotesk(
                                        color: PremiumDashboardColors.textPrimary,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                _buildChip(
                                  Icons.calendar_month,
                                  '${featured.raw['duration_weeks'] ?? featured.days.length} weeks',
                                  PremiumDashboardColors.purplePrimary,
                                ),
                                const SizedBox(width: 8),
                                _buildChip(
                                  Icons.category_rounded,
                                  featured.difficulty ??
                                      featured.raw['category']?.toString() ??
                                      'General',
                                  PremiumDashboardColors.tealPrimary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MobilePageRoute(
                                    child: const TraineeWorkoutScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  gradient:
                                      PremiumDashboardColors.purpleNeonGradient,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text(
                                    'Start Workout',
                                    style: GoogleFonts.spaceGrotesk(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'All Plans',
                        style: PremiumDashboardTextStyles.cardTitle.copyWith(
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...plans.map(
                        (plan) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _WorkoutCard(
                            title: plan.name,
                            duration:
                                '${plan.raw['duration_weeks'] ?? plan.days.length} weeks',
                            calories:
                                plan.raw['category']?.toString() ?? 'Custom',
                            difficulty: plan.difficulty ?? 'active',
                            color: PremiumDashboardColors.tealPrimary,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              AsyncStateView<List<MobileTrainingType>>(
                value: trainingAsync,
                onRetry: () => ref.invalidate(trainingTypesProvider),
                emptyTitle: 'No workouts in catalog',
                emptyMessage: 'Training types will appear here once added.',
                builder: (types) {
                  if (plansAsync.asData?.value.isNotEmpty == true) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Workouts',
                        style: PremiumDashboardTextStyles.cardTitle.copyWith(
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...types.take(6).map((type) {
                        final colors = [
                          PremiumDashboardColors.orangeAccent,
                          PremiumDashboardColors.tealPrimary,
                          PremiumDashboardColors.blueAccent,
                        ];
                        final color = colors[types.indexOf(type) % colors.length];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _WorkoutCard(
                            title: type.name,
                            duration: type.durationMinutes != null
                                ? '${type.durationMinutes} min'
                                : '30 min',
                            calories: type.category ?? 'General',
                            difficulty: 'All levels',
                            color: color,
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedFromCatalog extends StatelessWidget {
  final AsyncValue<List<MobileTrainingType>> trainingAsync;

  const _FeaturedFromCatalog({required this.trainingAsync});

  @override
  Widget build(BuildContext context) {
    return trainingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox.shrink(),
      data: (types) {
        if (types.isEmpty) return const SizedBox.shrink();
        final featured = types.first;
        return GlassCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                featured.name,
                style: PremiumDashboardTextStyles.cardTitle.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                featured.description ?? 'Start your training journey',
                style: PremiumDashboardTextStyles.cardSubtitle,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final String title;
  final String duration;
  final String calories;
  final String difficulty;
  final Color color;

  const _WorkoutCard({
    required this.title,
    required this.duration,
    required this.calories,
    required this.difficulty,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.8),
                  color.withValues(alpha: 0.4),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: PremiumDashboardTextStyles.cardTitle.copyWith(
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildInfoChip(Icons.access_time, duration),
                    const SizedBox(width: 8),
                    _buildInfoChip(Icons.local_fire_department, calories),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              difficulty,
              style: GoogleFonts.outfit(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: PremiumDashboardColors.textSecondary,
          size: 12,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: PremiumDashboardTextStyles.cardSubtitle.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}
