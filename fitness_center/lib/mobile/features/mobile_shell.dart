// ═══════════════════════════════════════════════════════════════
// Mobile Main Shell - with role-based bottom nav
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/mobile_theme.dart';
import '../providers/mobile_providers.dart';
import '../widgets/mobile_widgets.dart';
import 'home/trainer_home_screen.dart';
import 'home/trainee_home_screen.dart';
import 'workouts/workouts_list_screen.dart';
import 'nutrition/nutrition_list_screen.dart';
import 'tips/tips_list_screen.dart';
import 'subscription/subscription_screen.dart';
import 'subscription/trainer_subscribers_screen.dart';
import 'subscription/help_requests_screen.dart';
import 'attendance/attendance_screen.dart';
import 'profile/profile_screen.dart';

class MobileMainShell extends ConsumerStatefulWidget {
  const MobileMainShell({super.key});

  @override
  ConsumerState<MobileMainShell> createState() => _MobileMainShellState();
}

class _MobileMainShellState extends ConsumerState<MobileMainShell> {
  int _index = 0;

  // ─── Trainee nav items ────────────────────────────────────
  static const _traineeNav = <MobileNavItem>[
    MobileNavItem(label: 'الرئيسية', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    MobileNavItem(label: 'التمارين', icon: Icons.fitness_center_outlined, activeIcon: Icons.fitness_center_rounded),
    MobileNavItem(label: 'التغذية', icon: Icons.restaurant_outlined, activeIcon: Icons.restaurant_rounded),
    MobileNavItem(label: 'الاشتراك', icon: Icons.card_membership_outlined, activeIcon: Icons.card_membership_rounded),
    MobileNavItem(label: 'حسابي', icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
  ];

  // ─── Trainer nav items ────────────────────────────────────
  static const _trainerNav = <MobileNavItem>[
    MobileNavItem(label: 'الرئيسية', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    MobileNavItem(label: 'المتدربين', icon: Icons.people_outline_rounded, activeIcon: Icons.people_rounded),
    MobileNavItem(label: 'البرامج', icon: Icons.fitness_center_outlined, activeIcon: Icons.fitness_center_rounded),
    MobileNavItem(label: 'النصائح', icon: Icons.lightbulb_outline_rounded, activeIcon: Icons.lightbulb_rounded),
    MobileNavItem(label: 'حسابي', icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isTrainer = user.isTrainer;
    final items = isTrainer ? _trainerNav : _traineeNav;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: isTrainer
            ? _trainerScreens(user.id)
            : _traineeScreens(user.id),
      ),
      bottomNavigationBar: MobileBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: items,
      ),
    );
  }

  List<Widget> _traineeScreens(String userId) => [
        TraineeHomeScreen(userId: userId),
        const WorkoutsListScreen(),
        const NutritionListScreen(),
        SubscriptionScreen(userId: userId),
        const ProfileScreen(),
      ];

  List<Widget> _trainerScreens(String userId) => [
        TrainerHomeScreen(userId: userId),
        TrainerSubscribersScreen(trainerId: userId),
        const WorkoutsListScreen(),
        const TipsListScreen(),
        const ProfileScreen(),
      ];
}

// ─── Quick-action button (legacy support) ─────────────────
class QuickActionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  const QuickActionCard({super.key, required this.label, required this.icon, this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return MobileQuickAction(label: label, icon: icon, color: color, onTap: onTap);
  }
}

// ─── Notification screen shortcut ──────────────────────────
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    return Scaffold(
      appBar: MobileAppBar(title: 'الإشعارات', showGradient: true),
      body: user == null
          ? const SizedBox.shrink()
          : const _NotificationsList(),
    );
  }
}

class _NotificationsList extends ConsumerWidget {
  const _NotificationsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();
    final notifsAsync = ref.watch(notificationsProvider(user.id));
    return notifsAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return const MobileEmptyState(
            icon: Icons.notifications_off_outlined,
            title: 'لا توجد إشعارات',
            subtitle: 'ستظهر الإشعارات الجديدة هنا',
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            ref.read(notificationRefreshProvider.notifier).state++;
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final n = list[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: n.isRead
                      ? (Theme.of(context).brightness == Brightness.dark
                          ? MobileColors.darkSurface
                          : Colors.white)
                      : MobileColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: n.isRead
                        ? (Theme.of(context).brightness == Brightness.dark
                            ? MobileColors.darkBorder
                            : MobileColors.lightBorder)
                        : MobileColors.primary.withValues(alpha: 0.3),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: _colorForType(n.type).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_iconForType(n.type), color: _colorForType(n.type), size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (n.body != null && n.body!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              n.body!,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? MobileColors.darkText2
                                    : MobileColors.lightText2,
                              ),
                            ),
                          ],
                          const SizedBox(height: 4),
                          Text(
                            _formatTime(n.createdAt),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? MobileColors.darkText3
                                  : MobileColors.lightText3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
      loading: () => const MobileLoading(),
      error: (e, _) => MobileErrorView(message: e.toString()),
    );
  }

  Color _colorForType(String? type) {
    switch (type) {
      case 'session':
        return MobileColors.info;
      case 'subscription':
        return MobileColors.purple;
      case 'tip':
        return MobileColors.accent;
      case 'help_request':
        return MobileColors.danger;
      case 'workout':
        return MobileColors.primary;
      default:
        return MobileColors.primary;
    }
  }

  IconData _iconForType(String? type) {
    switch (type) {
      case 'session':
        return Icons.event_rounded;
      case 'subscription':
        return Icons.card_membership_rounded;
      case 'tip':
        return Icons.lightbulb_rounded;
      case 'help_request':
        return Icons.support_agent_rounded;
      case 'workout':
        return Icons.fitness_center_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  String _formatTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'قبل ${diff.inHours} س';
    if (diff.inDays < 7) return 'قبل ${diff.inDays} يوم';
    return '${t.day}/${t.month}/${t.year}';
  }
}
