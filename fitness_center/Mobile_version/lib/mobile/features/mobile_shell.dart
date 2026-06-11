// ═══════════════════════════════════════════════════════════════
// Mobile Shell — Role-Based Navigation (Trainer vs Trainee)
// IndexedStack preserves tab state; drawer wired to premium dashboard
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/mobile_theme.dart';
import '../core/i18n/app_localizations.dart';
import '../core/widgets/mobile_ui_utils.dart';
import '../core/widgets/offline_indicator.dart';
import '../providers/mobile_providers.dart';
import 'home/premium_dashboard_screen.dart';
import 'home/premium_dashboard_theme.dart';
import 'home/premium_statistics_screen.dart';
import 'home/premium_workouts_screen.dart';
import 'profile/premium_profile_screen.dart';
import 'sessions/premium_sessions_screen.dart';
import 'trainer/premium_trainer_trainees_screen.dart';
import 'trainer/premium_trainer_programs_screen.dart';
import 'attendance/attendance_screen.dart';
import 'trainer/trainer_schedule_screen.dart';
import 'trainer/trainer_tips_screen.dart';
import 'trainer/trainer_reviews_screen.dart';
import 'developer/developer_screen.dart';

class MobileMainShell extends ConsumerStatefulWidget {
  const MobileMainShell({super.key});
  @override
  ConsumerState<MobileMainShell> createState() => _MobileMainShellState();
}

class _MobileMainShellState extends ConsumerState<MobileMainShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AnimationController _pageTransitionController;
  late final Animation<double> _pageFadeAnimation;

  @override
  void initState() {
    super.initState();
    _pageTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _pageFadeAnimation = CurvedAnimation(
      parent: _pageTransitionController,
      curve: Curves.easeOutCubic,
    );
    _pageTransitionController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mobileShellScaffoldKeyProvider.notifier).state = _scaffoldKey;
    });
  }

  @override
  void dispose() {
    _pageTransitionController.dispose();
    super.dispose();
  }

  void _onTabChanged(int newIndex) {
    if (newIndex == _index) return;
    HapticHelper.medium();
    _pageTransitionController.reset();
    setState(() => _index = newIndex);
    _pageTransitionController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);
    final isTrainer = user?.isTrainer == true;
    final isDeveloper = user?.isDeveloper == true;

    final screens = isDeveloper
        ? <Widget>[const DeveloperScreen()]
        : isTrainer
        ? const <Widget>[
            PremiumDashboardScreen(),
            PremiumTrainerTraineesScreen(),
            PremiumTrainerProgramsScreen(),
            PremiumStatisticsScreen(),
            PremiumProfileScreen(),
          ]
        : const <Widget>[
            PremiumDashboardScreen(),
            PremiumWorkoutsScreen(),
            PremiumSessionsScreen(),
            PremiumStatisticsScreen(),
            PremiumProfileScreen(),
          ];

    final icons = isDeveloper
        ? <IconData>[Icons.developer_mode_rounded]
        : isTrainer
        ? <IconData>[
            Icons.home_rounded,
            Icons.people_rounded,
            Icons.fitness_center_rounded,
            Icons.bar_chart_rounded,
            Icons.person_rounded,
          ]
        : <IconData>[
            Icons.home_rounded,
            Icons.fitness_center_rounded,
            Icons.calendar_today_rounded,
            Icons.bar_chart_rounded,
            Icons.person_rounded,
          ];

    final labels = isDeveloper
        ? <String>['Developer']
        : isTrainer
        ? <String>[
            l10n.home,
            l10n.myTrainees,
            l10n.programs,
            l10n.statistics,
            l10n.profile,
          ]
        : <String>[
            l10n.home,
            l10n.workouts,
            l10n.sessions,
            l10n.statistics,
            l10n.profile,
          ];

    return Scaffold(
      key: _scaffoldKey,
      body: Column(
        children: [
          const OfflineIndicator(),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: PremiumDashboardColors.bgGradient,
              ),
              child: FadeTransition(
                opacity: _pageFadeAnimation,
                child: IndexedStack(
                  index: _index,
                  children: screens,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: isDeveloper
          ? null
          : Drawer(
              child: Container(
                color: MobileColors.darkSurface,
                child: SafeArea(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              MobileColors.primary,
                              MobileColors.primary.withValues(alpha: 0.8),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: const Color(0xFF051424),
                              child: Icon(
                                isTrainer
                                    ? Icons.fitness_center_rounded
                                    : Icons.person_rounded,
                                color: MobileColors.primary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.fullName ?? 'User',
                                    style: GoogleFonts.inter(
                                      color: MobileColors.darkTextOnPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    isTrainer ? 'Trainer' : 'Member',
                                    style: GoogleFonts.inter(
                                      color: const Color(
                                        0xFF051424,
                                      ).withValues(alpha: 0.7),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: [
                            if (isTrainer) ...[
                              _DrawerItem(
                                icon: Icons.schedule_rounded,
                                label: 'Schedule',
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MobilePageRoute(
                                      child: const TrainerScheduleScreen(),
                                    ),
                                  );
                                },
                              ),
                              _DrawerItem(
                                icon: Icons.lightbulb_rounded,
                                label: 'Tips',
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MobilePageRoute(
                                      child: const TrainerTipsScreen(),
                                    ),
                                  );
                                },
                              ),
                              _DrawerItem(
                                icon: Icons.star_rounded,
                                label: 'Reviews',
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MobilePageRoute(
                                      child: const TrainerReviewsScreen(),
                                    ),
                                  );
                                },
                              ),
                              const Divider(
                                color: MobileColors.darkBorder,
                                height: 32,
                              ),
                            ] else ...[
                              _DrawerItem(
                                icon: Icons.qr_code_scanner_rounded,
                                label: l10n.attendance,
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MobilePageRoute(
                                      child: const AttendanceScreen(),
                                    ),
                                  );
                                },
                              ),
                              const Divider(
                                color: MobileColors.darkBorder,
                                height: 32,
                              ),
                            ],
                            _DrawerItem(
                              icon: Icons.logout_rounded,
                              label: 'Logout',
                              onTap: () async {
                                Navigator.pop(context);
                                await ref
                                    .read(mobileAuthProvider.notifier)
                                    .logout();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      bottomNavigationBar: Container(
        margin: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.of(context).viewPadding.bottom,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface2.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: MobileColors.darkBorder.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(isDeveloper ? 1 : 5, (i) {
            final isActive = _index == i;
            return GestureDetector(
              onTap: () => _onTabChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: isActive ? 16 : 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive ? MobileColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: MobileColors.primary.withValues(alpha: 0.3),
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
                      icons[i],
                      color: isActive
                          ? MobileColors.darkTextOnPrimary
                          : MobileColors.darkText3,
                      size: 22,
                    ),
                    if (isActive) ...[
                      const SizedBox(width: 8),
                      Text(
                        labels[i],
                        style: GoogleFonts.inter(
                          color: const Color(0xFF051424),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: MobileColors.darkText, size: 24),
      title: Text(
        label,
        style: GoogleFonts.inter(
          color: MobileColors.darkText,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
