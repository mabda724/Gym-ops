// ═══════════════════════════════════════════════════════════════
// Trainee Home Screen
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/mobile_theme.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import '../workouts/workout_today_screen.dart';
import '../workouts/workouts_list_screen.dart';
import '../nutrition/nutrition_list_screen.dart';
import '../subscription/subscription_screen.dart';
import '../subscription/request_coach_screen.dart';
import '../tips/tips_list_screen.dart';
import '../profile/profile_screen.dart';
import '../mobile_shell.dart';
import '../../../core/widgets/onboarding_overlay.dart';
import '../../../core/config/onboarding_data.dart';

class TraineeHomeScreen extends ConsumerWidget {
  final String userId;
  const TraineeHomeScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final statsAsync = ref.watch(traineeStatsProvider(userId));
    final activeSubAsync = ref.watch(myActiveSubscriptionProvider(userId));
    final activeCheckInAsync = ref.watch(activeCheckInProvider(userId));

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.mobileTrainee,
      autoStart: true,
      child: Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(subscriptionRefreshProvider.notifier).state++;
          ref.read(workoutRefreshProvider.notifier).state++;
          ref.read(nutritionRefreshProvider.notifier).state++;
          ref.read(attendanceRefreshProvider.notifier).state++;
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting(),
                                style: GoogleFonts.inter(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.fullName ?? 'مرحباً',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                          ),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 20),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ProfileScreen()),
                          ),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                user?.initials ?? 'T',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Active check-in
                    activeCheckInAsync.when(
                      data: (active) => _checkInCard(context, ref, active),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              // Active subscription card
              activeSubAsync.when(
                data: (sub) {
                  if (sub == null) return _noSubscriptionCard(context, ref);
                  return _activeSubscriptionCard(context, sub);
                },
                loading: () => const SizedBox(height: 16),
                error: (_, __) => const SizedBox.shrink(),
              ),

              // Stats
              Padding(
                padding: const EdgeInsets.all(16),
                child: statsAsync.when(
                  data: (stats) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نشاطك',
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: MobileStatCard(
                              title: 'تمارين هذا الشهر',
                              value: '${stats['workoutsThisMonth'] ?? 0}',
                              icon: Icons.fitness_center_rounded,
                              color: MobileColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MobileStatCard(
                              title: 'ساعات التمرين',
                              value: '${((stats['totalMinutesThisMonth'] ?? 0) / 60).toStringAsFixed(1)}',
                              icon: Icons.timer_rounded,
                              color: MobileColors.info,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: MobileStatCard(
                              title: 'سعرات حرقتها',
                              value: '${stats['totalCaloriesThisMonth'] ?? 0}',
                              icon: Icons.local_fire_department_rounded,
                              color: MobileColors.danger,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MobileStatCard(
                              title: 'حضور هذا الشهر',
                              value: '${stats['attendanceThisMonth'] ?? 0}',
                              icon: Icons.event_available_rounded,
                              color: MobileColors.purple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () => const MobileLoading(),
                  error: (e, _) => MobileErrorView(message: e.toString()),
                ),
              ),

              // Quick actions
              const MobileSectionHeader(title: 'إجراءات سريعة', icon: Icons.flash_on_rounded),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.9,
                  children: [
                    MobileQuickAction(
                      label: 'تمرين اليوم',
                      icon: Icons.play_circle_filled_rounded,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const WorkoutTodayScreen()),
                        );
                      },
                    ),
                    MobileQuickAction(
                      label: 'برامجي',
                      icon: Icons.fitness_center_rounded,
                      color: MobileColors.info,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const WorkoutsListScreen()),
                        );
                      },
                    ),
                    MobileQuickAction(
                      label: 'التغذية',
                      icon: Icons.restaurant_rounded,
                      color: MobileColors.accent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NutritionListScreen()),
                        );
                      },
                    ),
                    MobileQuickAction(
                      label: 'طلب مدرب',
                      icon: Icons.support_agent_rounded,
                      color: MobileColors.danger,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RequestCoachScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Today's tip
              const MobileSectionHeader(title: 'نصيحة اليوم', icon: Icons.lightbulb_rounded),
              const _TodayTip(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _checkInCard(BuildContext context, WidgetRef ref, dynamic active) {
    if (active != null) {
      final since = DateTime.now().difference(active.checkIn);
      final hours = since.inHours;
      final mins = since.inMinutes % 60;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.check_circle_rounded, color: MobileColors.success, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أنت في النادي', style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('منذ ${hours > 0 ? '$hours س ' : ''}$mins د',
                      style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(mobileServiceProvider).checkOut(active.id);
                ref.read(attendanceRefreshProvider.notifier).state++;
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تسجيل الخروج')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: MobileColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              child: const Text('خروج', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.login_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('سجّل دخولك للنادي اليوم',
                style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(mobileServiceProvider).checkIn(userId, branch: ref.read(mobileAuthProvider)?.branch);
              ref.read(attendanceRefreshProvider.notifier).state++;
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تسجيل الدخول')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: MobileColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            child: const Text('دخول', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _noSubscriptionCard(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MobileColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MobileColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: MobileColors.info,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.card_membership_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('لا يوجد اشتراك نشط', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('اشترك مع مدرب لمتابعة تمارينك',
                    style: GoogleFonts.inter(fontSize: 12, color: MobileColors.info)),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SubscriptionScreen(userId: userId)),
              );
            },
            child: const Text('اشترك'),
          ),
        ],
      ),
    );
  }

  Widget _activeSubscriptionCard(BuildContext context, sub) {
    final daysLeft = sub.daysRemaining;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SubscriptionScreen(userId: userId)),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.card_membership_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sub.planName ?? 'اشتراك',
                    style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'متبقي $daysLeft يوم',
                    style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.9), fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'صباح الخير';
    if (h < 17) return 'مساء الخير';
    return 'مساء النور';
  }
}

class _TodayTip extends ConsumerWidget {
  const _TodayTip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tipsAsync = ref.watch(tipsProvider(null));
    return tipsAsync.when(
      data: (tips) {
        if (tips.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TipsListScreen())),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? MobileColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: MobileColors.accent, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('لا توجد نصائح حالياً',
                          style: GoogleFonts.inter(fontSize: 13, color: isDark ? MobileColors.darkText2 : MobileColors.lightText2)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final tip = tips.first;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TipsListScreen())),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(tip.title,
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.95), fontSize: 13, height: 1.5),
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
}
