// ═══════════════════════════════════════════════════════════════
// Trainer Home Screen
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/mobile_theme.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import '../subscription/help_requests_screen.dart';
import '../subscription/trainer_subscribers_screen.dart';
import '../workouts/workout_templates_screen.dart';
import '../tips/tips_list_screen.dart';
import '../profile/profile_screen.dart';
import '../mobile_shell.dart';
import '../../../core/widgets/onboarding_overlay.dart';
import '../../../core/config/onboarding_data.dart';

class TrainerHomeScreen extends ConsumerWidget {
  final String userId;
  const TrainerHomeScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final statsAsync = ref.watch(trainerStatsProvider(userId));
    final pendingAsync = ref.watch(pendingHelpRequestsCountProvider(userId));
    final activeCheckInAsync = ref.watch(activeCheckInProvider(userId));

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.mobileTrainer,
      autoStart: true,
      child: Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(subscriptionRefreshProvider.notifier).state++;
          ref.read(helpRequestRefreshProvider.notifier).state++;
          ref.read(attendanceRefreshProvider.notifier).state++;
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gradient header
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
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                            );
                          },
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

                    // Check-in / Check-out card
                    activeCheckInAsync.when(
                      data: (active) => _checkInCard(context, ref, active),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              // Pending help requests alert
              pendingAsync.when(
                data: (count) {
                  if (count == 0) return const SizedBox.shrink();
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HelpRequestsScreen()),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: MobileColors.danger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MobileColors.danger.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38, height: 38,
                            decoration: BoxDecoration(
                              color: MobileColors.danger,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$count طلب مساعدة جديد',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'متدربون يطلبون مساعدتك ليوم واحد',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: Theme.of(context).brightness == Brightness.dark
                                        ? MobileColors.darkText3
                                        : MobileColors.lightText3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_left_rounded, size: 20),
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),

              // Stats grid
              Padding(
                padding: const EdgeInsets.all(16),
                child: statsAsync.when(
                  data: (stats) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نظرة عامة',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: MobileStatCard(
                              title: 'المشتركون النشطون',
                              value: '${stats['activeSubscribers'] ?? 0}',
                              icon: Icons.people_rounded,
                              color: MobileColors.primary,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TrainerSubscribersScreen(trainerId: userId),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MobileStatCard(
                              title: 'إجمالي المشتركين',
                              value: '${stats['totalSubscribers'] ?? 0}',
                              icon: Icons.groups_rounded,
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
                              title: 'طلبات معلقة',
                              value: '${stats['pendingRequests'] ?? 0}',
                              icon: Icons.support_agent_rounded,
                              color: MobileColors.danger,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const HelpRequestsScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MobileStatCard(
                              title: 'نصائح منشورة',
                              value: '${stats['totalTips'] ?? 0}',
                              icon: Icons.lightbulb_rounded,
                              color: MobileColors.accent,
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
                      label: 'متدربيني',
                      icon: Icons.people_rounded,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TrainerSubscribersScreen(trainerId: userId)),
                        );
                      },
                    ),
                    MobileQuickAction(
                      label: 'البرامج',
                      icon: Icons.fitness_center_rounded,
                      color: MobileColors.info,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const WorkoutTemplatesScreen()),
                        );
                      },
                    ),
                    MobileQuickAction(
                      label: 'النصائح',
                      icon: Icons.lightbulb_rounded,
                      color: MobileColors.accent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const TipsListScreen()),
                        );
                      },
                    ),
                    MobileQuickAction(
                      label: 'طلبات',
                      icon: Icons.support_agent_rounded,
                      color: MobileColors.danger,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HelpRequestsScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _checkInCard(BuildContext context, WidgetRef ref, dynamic active) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.check_circle_rounded, color: MobileColors.success, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أنت مسجل دخول',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'منذ ${hours > 0 ? '$hours س ' : ''}$mins د',
                    style: GoogleFonts.inter(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                  ),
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
            child: Text(
              'سجّل دخولك للنادي اليوم',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final currentUser = ref.read(mobileAuthProvider);
              await ref.read(mobileServiceProvider).checkIn(
                    userId,
                    branch: currentUser?.branch,
                  );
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

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'صباح الخير';
    if (h < 17) return 'مساء الخير';
    return 'مساء النور';
  }
}
