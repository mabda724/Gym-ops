// ═══════════════════════════════════════════════════════════════
// Redesigned Member Dashboard — Logical hierarchy, better space utilization
// Removed redundancy, improved UX with proper information architecture
// ═══════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';
import '../nutrition/nutrition_screen.dart';
import '../progress/progress_screen.dart';
import '../shop/shop_screen.dart';
import '../classes/classes_screen.dart';
import '../workouts/trainee_workout_screen.dart';
import '../profile/profile_screen.dart';
import '../../core/widgets/quick_action_sheet.dart';
import '../../core/widgets/marketing_carousel.dart';
import '../../core/widgets/session_timeline_widget.dart';
import '../../core/widgets/health_goals_widget.dart';
import '../../core/widgets/medical_history_widget.dart';
import '../../models/mobile_models.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _fadeController.forward();

    // Auto-refresh every 60 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      ref.invalidate(dashboardStatsProvider);
      ref.invalidate(scheduleSessionsProvider);
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(mobileAuthProvider);
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();

    final statsAsync = ref.watch(dashboardStatsProvider);
    final scheduleAsync = ref.watch(scheduleSessionsProvider);

    // Design Rule: User-State Adaptive Logic
    final userState = user?.userState ?? UserState.new_user;

    // Build carousel items with localized text
    final carouselItems = [
      MarketingCarouselItem(
        imagePath: 'assets/images/gym_workout_1.jpg',
        title: l10n.carousel1Title,
        subtitle: l10n.carousel1Subtitle,
        ctaText: l10n.carousel1CTA,
        fallbackGradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MobileColors.primary, MobileColors.primaryMuted],
        ),
      ),
      MarketingCarouselItem(
        imagePath: 'assets/images/trainer_session.jpg',
        title: l10n.carousel2Title,
        subtitle: l10n.carousel2Subtitle,
        ctaText: l10n.carousel2CTA,
        fallbackGradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MobileColors.info, MobileColors.primary],
        ),
      ),
      MarketingCarouselItem(
        imagePath: 'assets/images/group_fitness.jpg',
        title: l10n.carousel3Title,
        subtitle: l10n.carousel3Subtitle,
        ctaText: l10n.carousel3CTA,
        fallbackGradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MobileColors.success, MobileColors.info],
        ),
      ),
      MarketingCarouselItem(
        imagePath: 'assets/images/gym_equipment.jpg',
        title: l10n.carousel4Title,
        subtitle: l10n.carousel4Subtitle,
        ctaText: l10n.carousel4CTA,
        fallbackGradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MobileColors.purple, MobileColors.primary],
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            HapticHelper.light();
            ref.invalidate(dashboardStatsProvider);
            ref.invalidate(scheduleSessionsProvider);
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: MobileColors.primary,
          backgroundColor: MobileColors.darkSurface,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // REDESIGNED: Compact Header - Greeting + Date in one line
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Greeting
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (userState == UserState.new_user)
                              Text(
                                l10n.welcomeFitnessJourney,
                                style: GoogleFonts.spaceGrotesk(
                                  color: MobileColors.darkText,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              )
                            else
                              Text(
                                l10n.welcomeBackUser.replaceAll(
                                  '{name}',
                                  user?.firstName ?? l10n.member,
                                ),
                                style: GoogleFonts.spaceGrotesk(
                                  color: MobileColors.darkText,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              _formatDate(now),
                              style: GoogleFonts.outfit(
                                color: MobileColors.darkText3,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // User avatar
                      GestureDetector(
                        onTap: () {
                          HapticHelper.light();
                          Navigator.push(
                            context,
                            MobilePageRoute(child: const ProfileScreen()),
                          );
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: MobileColors.darkSurface2,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: MobileColors.primary.withValues(
                                alpha: 0.3,
                              ),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: MobileColors.primary,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Quick Actions — Prominent placement at top for instant access
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      l10n.quickActions,
                      style: GoogleFonts.spaceGrotesk(
                        color: MobileColors.darkText,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _QuickActionsRow(l10n: l10n),
                  const SizedBox(height: 24),

                  // Marketing Carousel
                  MarketingCarousel(
                    items: carouselItems,
                    height: 220,
                    interval: const Duration(seconds: 3),
                  ),
                  const SizedBox(height: 24),

                  // Health & Goals Tracking Section
                  HealthGoalsWidget(
                    goals: _getSampleGoals(),
                    healthRecords: _getSampleHealthRecords(),
                    l10n: l10n,
                  ),
                  const SizedBox(height: 24),

                  // Primary Action Cards (2x2 Grid) - Prominent placement
                  if (userState == UserState.new_user)
                    _NewUserActionCards(l10n: l10n, user: user)
                  else
                    _ActionCardsGrid(
                      l10n: l10n,
                      statsAsync: statsAsync,
                      userState: userState,
                    ),

                  const SizedBox(height: 24),

                  // Today's Schedule - Clear hierarchy
                  _TodayScheduleCard(
                    l10n: l10n,
                    scheduleAsync: scheduleAsync,
                    userState: userState,
                  ),

                  const SizedBox(height: 24),

                  // Medical History Section (Collapsible)
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: MobileColors.danger.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.medical_information_rounded,
                        color: MobileColors.danger,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      l10n.medicalHistory,
                      style: GoogleFonts.spaceGrotesk(
                        color: MobileColors.darkText,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      Icons.expand_more_rounded,
                      color: MobileColors.darkText3,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: MedicalHistoryWidget(
                          conditions: _getSampleConditions(),
                          emergencyContacts: _getSampleEmergencyContacts(),
                          l10n: l10n,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Session Timeline Section — Horizontal cards
                  SessionTimelineWidget(
                    sessions: _getSampleSessions(),
                    l10n: l10n,
                  ),
                  const SizedBox(height: 24),

                  // Compact Stats Row (Horizontal) - Space-efficient
                  if (userState != UserState.new_user)
                    statsAsync.when(
                      loading: () => SkeletonCard(height: 80),
                      error: (_, __) => const SizedBox(),
                      data: (stats) => _CompactStatsRow(
                        l10n: l10n,
                        members: stats['members'] ?? 0,
                        coaches: stats['coaches'] ?? 0,
                        sessions: stats['sessions'] ?? 0,
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Progress Chart (for REPEAT_USER and SUPER_USER only)
                  if (userState != UserState.new_user)
                    _ProgressSection(
                      l10n: l10n,
                      statsAsync: statsAsync,
                      userState: userState,
                    ),

                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper to get day-of-week name from weekday number
  String _dayOfWeekName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  // Helper to add minutes to a time string like "09:00"
  String _addMinutes(String time, int minutes) {
    try {
      final parts = time.split(':');
      if (parts.length < 2) return time;
      var hour = int.parse(parts[0]);
      var min = int.parse(parts[1]);
      min += minutes;
      while (min >= 60) {
        min -= 60;
        hour++;
      }
      hour = hour % 24;
      return '${hour.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';
    } catch (_) {
      return time;
    }
  }

  // Helper method to format date
  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  // ─── REDESIGNED COMPONENTS ─────────────────────────────────────────

  // New User Action Cards (2x2 Grid)
  Widget _NewUserActionCards({required AppLocalizations l10n, user}) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: l10n.startWorkout,
                icon: Icons.fitness_center_rounded,
                color: MobileColors.primary,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const TraineeWorkoutScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                title: l10n.trackNutrition,
                icon: Icons.restaurant_rounded,
                color: MobileColors.info,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const NutritionScreen()),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: l10n.bookSession,
                icon: Icons.event_rounded,
                color: MobileColors.success,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const ClassesScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                title: l10n.viewShop,
                icon: Icons.shopping_bag_rounded,
                color: MobileColors.purple,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const ShopScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Action Cards Grid (2x2) - Better space utilization
  Widget _ActionCardsGrid({
    required AppLocalizations l10n,
    required AsyncValue statsAsync,
    required UserState userState,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: l10n.workout,
                subtitle: l10n.startTraining,
                icon: Icons.fitness_center_rounded,
                color: MobileColors.primary,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const TraineeWorkoutScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                title: l10n.nutrition,
                subtitle: l10n.trackMeals,
                icon: Icons.restaurant_rounded,
                color: MobileColors.info,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const NutritionScreen()),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: l10n.progress,
                subtitle: l10n.viewStats,
                icon: Icons.show_chart_rounded,
                color: MobileColors.success,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const ProgressScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                title: l10n.shop,
                subtitle: l10n.buyProducts,
                icon: Icons.shopping_bag_rounded,
                color: MobileColors.purple,
                onTap: () {
                  HapticHelper.medium();
                  Navigator.push(
                    context,
                    MobilePageRoute(child: const ShopScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Single Action Card
  Widget _ActionCard({
    required String title,
    String? subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.outfit(
                color: MobileColors.darkText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.outfit(
                  color: MobileColors.darkText3,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Compact Stats Row - Space-efficient horizontal stats
  Widget _CompactStatsRow({
    required AppLocalizations l10n,
    required int members,
    required int coaches,
    required int sessions,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _CompactStat(
            value: '$members',
            label: l10n.totalMembers,
            icon: Icons.people_rounded,
            color: MobileColors.success,
          ),
          Container(width: 1, height: 30, color: MobileColors.darkBorder),
          _CompactStat(
            value: '$coaches',
            label: l10n.totalCoaches,
            icon: Icons.sports_gymnastics_rounded,
            color: MobileColors.warning,
          ),
          Container(width: 1, height: 30, color: MobileColors.darkBorder),
          _CompactStat(
            value: '$sessions',
            label: l10n.sessionsLabel,
            icon: Icons.fitness_center_rounded,
            color: MobileColors.primary,
          ),
        ],
      ),
    );
  }

  // Single Compact Stat
  Widget _CompactStat({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                color: MobileColors.darkText,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.outfit(
            color: MobileColors.darkText3,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // Today's Schedule Card - Clear hierarchy
  Widget _TodayScheduleCard({
    required AppLocalizations l10n,
    required AsyncValue scheduleAsync,
    required UserState userState,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.todaysSchedule,
                style: GoogleFonts.spaceGrotesk(
                  color: MobileColors.darkText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: MobileColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  DateTime.now().day.toString(),
                  style: GoogleFonts.spaceGrotesk(
                    color: MobileColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          scheduleAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: MobileColors.primary),
            ),
            error: (_, __) => const SizedBox(),
            data: (sessions) {
              final todayDay = _dayOfWeekName(DateTime.now().weekday);

              final todaySessions = sessions
                  .where(
                    (s) => s.dayOfWeek?.toLowerCase() == todayDay.toLowerCase(),
                  )
                  .toList();

              if (todaySessions.isEmpty) {
                return Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available_rounded,
                        color: MobileColors.darkText3,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.noSessionsToday,
                        style: GoogleFonts.outfit(
                          color: MobileColors.darkText3,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {
                          HapticHelper.light();
                          Navigator.push(
                            context,
                            MobilePageRoute(child: const ClassesScreen()),
                          );
                        },
                        child: Text(
                          'Book a session',
                          style: GoogleFonts.outfit(
                            color: MobileColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: todaySessions.take(3).map((session) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 40,
                          decoration: BoxDecoration(
                            color: MobileColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                        Text(
                          session.className ?? l10n.workout,
                                style: GoogleFonts.outfit(
                                  color: MobileColors.darkText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${session.startTime ?? '--:--'} - ${session.startTime != null ? _addMinutes(session.startTime!, session.durationMinutes ?? 60) : '--:--'}',
                                style: GoogleFonts.outfit(
                                  color: MobileColors.darkText3,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: MobileColors.darkText3,
                          size: 14,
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
    );
  }

  // Progress Section - Optimized for REPEAT_USER and SUPER_USER
  Widget _ProgressSection({
    required AppLocalizations l10n,
    required AsyncValue statsAsync,
    required UserState userState,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.weeklyProgress,
            style: GoogleFonts.spaceGrotesk(
              color: MobileColors.darkText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          statsAsync.when(
            loading: () => SkeletonCard(height: 120),
            error: (_, __) => const SizedBox(),
            data: (stats) {
              final totalSessions = stats['sessions'] ?? 0;
              final totalMembers = stats['members'] ?? 0;

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _ProgressRing(
                          progress: totalSessions > 0 ? (totalMembers / (totalSessions + totalMembers)).clamp(0.0, 1.0) : 0.0,
                          size: 80,
                          strokeWidth: 8,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$totalMembers / $totalSessions',
                              style: GoogleFonts.spaceGrotesk(
                                color: MobileColors.darkText,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.membersSessions,
                              style: GoogleFonts.outfit(
                                color: MobileColors.darkText3,
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // Simplified Progress Ring
  Widget _ProgressRing({
    required double progress,
    required double size,
    required double strokeWidth,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: strokeWidth,
            backgroundColor: MobileColors.darkSurface,
            valueColor: AlwaysStoppedAnimation<Color>(MobileColors.primary),
          ),
          Text(
            '${(progress * 100).toInt()}%',
            style: GoogleFonts.spaceGrotesk(
              color: MobileColors.darkText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // Sample data generators for demonstration
  List<FitnessGoalTarget> _getSampleGoals() {
    final now = DateTime.now();
    return [
      FitnessGoalTarget(
        id: '1',
        memberId: 'sample',
        goalType: FitnessGoal.weightLoss,
        targetValue: 75.0,
        currentValue: 82.5,
        targetDate: now.add(const Duration(days: 90)),
        createdAt: now.subtract(const Duration(days: 30)),
        raw: {},
      ),
      FitnessGoalTarget(
        id: '2',
        memberId: 'sample',
        goalType: FitnessGoal.muscleGain,
        targetValue: 45.0,
        currentValue: 38.2,
        targetDate: now.add(const Duration(days: 120)),
        createdAt: now.subtract(const Duration(days: 45)),
        raw: {},
      ),
      FitnessGoalTarget(
        id: '3',
        memberId: 'sample',
        goalType: FitnessGoal.strength,
        targetValue: 100.0,
        currentValue: 75.0,
        targetDate: now.add(const Duration(days: 60)),
        createdAt: now.subtract(const Duration(days: 15)),
        raw: {},
      ),
    ];
  }

  List<HealthRecord> _getSampleHealthRecords() {
    final now = DateTime.now();
    return [
      HealthRecord(
        id: '1',
        memberId: 'sample',
        metric: HealthMetric.weight,
        value: 82.5,
        recordedAt: now,
        raw: {},
      ),
      HealthRecord(
        id: '2',
        memberId: 'sample',
        metric: HealthMetric.bodyFat,
        value: 18.5,
        recordedAt: now.subtract(const Duration(days: 7)),
        raw: {},
      ),
      HealthRecord(
        id: '3',
        memberId: 'sample',
        metric: HealthMetric.muscleMass,
        value: 38.2,
        recordedAt: now.subtract(const Duration(days: 14)),
        raw: {},
      ),
    ];
  }

  List<SessionAttendance> _getSampleSessions() {
    final now = DateTime.now();
    return [
      SessionAttendance(
        id: '1',
        memberId: 'sample',
        sessionId: 'session_001',
        status: SessionStatus.attended,
        sessionDate: now.subtract(const Duration(days: 1)),
        raw: {},
      ),
      SessionAttendance(
        id: '2',
        memberId: 'sample',
        sessionId: 'session_002',
        status: SessionStatus.attended,
        sessionDate: now.subtract(const Duration(days: 3)),
        raw: {},
      ),
      SessionAttendance(
        id: '3',
        memberId: 'sample',
        sessionId: 'session_003',
        status: SessionStatus.excused,
        sessionDate: now.subtract(const Duration(days: 7)),
        reason: 'Illness',
        raw: {},
      ),
      SessionAttendance(
        id: '4',
        memberId: 'sample',
        sessionId: 'session_004',
        status: SessionStatus.scheduled,
        sessionDate: now.add(const Duration(days: 2)),
        raw: {},
      ),
      SessionAttendance(
        id: '5',
        memberId: 'sample',
        sessionId: 'session_005',
        status: SessionStatus.scheduled,
        sessionDate: now.add(const Duration(days: 5)),
        raw: {},
      ),
    ];
  }

  List<MedicalCondition> _getSampleConditions() {
    return [
      MedicalCondition(
        id: '1',
        memberId: 'sample',
        conditionName: 'Asthma',
        severity: 'moderate',
        diagnosedDate: '2020-05-15',
        treatment: 'Inhaler as needed',
        medications: 'Albuterol',
        isEmergency: false,
        raw: {},
      ),
    ];
  }

  List<EmergencyContact> _getSampleEmergencyContacts() {
    return [
      EmergencyContact(
        id: '1',
        memberId: 'sample',
        name: 'Jane Doe',
        relationship: 'Spouse',
        phone: '+1-555-010-1234',
        isPrimary: true,
        raw: {},
      ),
      EmergencyContact(
        id: '2',
        memberId: 'sample',
        name: 'John Doe',
        relationship: 'Brother',
        phone: '+1-555-010-5678',
        isPrimary: false,
        raw: {},
      ),
    ];
  }
}

// ─── Quick Actions Row — Compact horizontal action buttons ───
class _QuickActionsRow extends StatelessWidget {
  final AppLocalizations l10n;
  const _QuickActionsRow({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickAction(
        icon: Icons.fitness_center_rounded,
        label: l10n.startWorkout,
        color: MobileColors.primary,
        onTap: () => Navigator.push(
          context,
          MobilePageRoute(child: const TraineeWorkoutScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.restaurant_rounded,
        label: l10n.logMeal,
        color: MobileColors.info,
        onTap: () => Navigator.push(
          context,
          MobilePageRoute(child: const NutritionScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.event_rounded,
        label: l10n.bookSession,
        color: MobileColors.success,
        onTap: () => Navigator.push(
          context,
          MobilePageRoute(child: const ClassesScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.shopping_bag_rounded,
        label: l10n.viewShop,
        color: MobileColors.purple,
        onTap: () => Navigator.push(
          context,
          MobilePageRoute(child: const ShopScreen()),
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: actions.map((action) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () {
                  HapticHelper.medium();
                  action.onTap();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: MobileColors.darkSurface2,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: action.color.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: action.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          action.icon,
                          color: action.color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        action.label,
                        style: GoogleFonts.outfit(
                          color: MobileColors.darkText2,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}
