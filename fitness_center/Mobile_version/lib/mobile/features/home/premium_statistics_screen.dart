import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/widgets/async_state_widgets.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import 'premium_dashboard_theme.dart';
import 'premium_glass_widgets.dart' as premium;

class PremiumStatisticsScreen extends ConsumerWidget {
  const PremiumStatisticsScreen({super.key});

  String _formatCount(int value) {
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return '$value';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);
    final analyticsAsync = user == null
        ? const AsyncValue<Map<String, double>>.data({})
        : ref.watch(analyticsSummaryProvider(user.customerId));
    final logsAsync = user == null
        ? const AsyncValue<List<MobileWorkoutLog>>.data([])
        : ref.watch(workoutLogsProvider(user.customerId));

    final analytics = analyticsAsync.asData?.value ?? {};
    final calories = analytics['calories_burned']?.round() ?? 0;
    final hours = analytics['hours_active']?.round() ?? 0;
    final workouts = logsAsync.asData?.value.length ?? 0;

    final workoutProgress = workouts > 0 ? (workouts / 12).clamp(0.0, 1.0) : 0.0;
    final calorieProgress =
        calories > 0 ? (calories / 15000).clamp(0.0, 1.0) : 0.0;
    final hoursProgress = hours > 0 ? (hours / 40).clamp(0.0, 1.0) : 0.0;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          HapticHelper.light();
          ref.invalidate(dashboardStatsProvider);
          if (user != null) {
            ref.invalidate(analyticsSummaryProvider(user.customerId));
            ref.invalidate(workoutLogsProvider(user.customerId));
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
              Text('Statistics', style: PremiumDashboardTextStyles.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Track your fitness journey',
                style: PremiumDashboardTextStyles.subtitleMedium,
              ),
              const SizedBox(height: 32),
              premium.GlassCard(
                borderRadius: 28,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Weekly Progress',
                          style: PremiumDashboardTextStyles.cardTitle,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: PremiumDashboardColors.tealPrimary
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.trending_up_rounded,
                                color: PremiumDashboardColors.tealPrimary,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                workouts > 0 ? '+$workouts' : '0',
                                style: GoogleFonts.outfit(
                                  color: PremiumDashboardColors.tealPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildProgressBar(
                      label: 'Workouts',
                      value: workoutProgress,
                      color: PremiumDashboardColors.purplePrimary,
                    ),
                    const SizedBox(height: 16),
                    _buildProgressBar(
                      label: 'Calories Burned',
                      value: calorieProgress,
                      color: PremiumDashboardColors.orangeAccent,
                    ),
                    const SizedBox(height: 16),
                    _buildProgressBar(
                      label: 'Hours Active',
                      value: hoursProgress,
                      color: PremiumDashboardColors.tealPrimary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AsyncStateView<Map<String, int>>(
                value: statsAsync,
                onRetry: () => ref.invalidate(dashboardStatsProvider),
                builder: (stats) => Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.fitness_center_rounded,
                            label: 'Total Workouts',
                            value: _formatCount(workouts),
                            color: PremiumDashboardColors.purplePrimary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.local_fire_department_rounded,
                            label: 'Calories Burned',
                            value: _formatCount(calories),
                            color: PremiumDashboardColors.orangeAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.access_time_rounded,
                            label: 'Total Hours',
                            value: _formatCount(hours),
                            color: PremiumDashboardColors.tealPrimary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.people_rounded,
                            label: 'Active Members',
                            value: _formatCount(stats['members'] ?? 0),
                            color: PremiumDashboardColors.blueAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              premium.GlassCard(
                borderRadius: 28,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Activity Overview',
                      style: PremiumDashboardTextStyles.cardTitle,
                    ),
                    const SizedBox(height: 20),
                    logsAsync.when(
                      loading: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      ),
                      error: (_, __) => Text(
                        'Unable to load activity logs',
                        style: PremiumDashboardTextStyles.cardSubtitle,
                      ),
                      data: (logs) {
                        if (logs.isEmpty) {
                          return Text(
                            'Complete workouts to see your activity here.',
                            style: PremiumDashboardTextStyles.cardSubtitle,
                          );
                        }
                        return Column(
                          children: logs.take(5).map((log) {
                            final name = log.dayName ?? 'Workout';
                            final duration =
                                log.durationMinutes?.toString() ?? '—';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: PremiumDashboardColors.tealPrimary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: PremiumDashboardTextStyles.cardTitle
                                          .copyWith(fontSize: 14),
                                    ),
                                  ),
                                  Text(
                                    '$duration min',
                                    style: PremiumDashboardTextStyles.cardSubtitle,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar({
    required String label,
    required double value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                color: PremiumDashboardColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: GoogleFonts.outfit(
                color: PremiumDashboardColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: PremiumDashboardColors.glassOverlayLight,
            borderRadius: BorderRadius.circular(4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: FractionallySizedBox(
              widthFactor: value,
              alignment: Alignment.centerLeft,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.8),
                      color.withValues(alpha: 0.6),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return premium.GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.8),
                  color.withValues(alpha: 0.4),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              color: PremiumDashboardColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
