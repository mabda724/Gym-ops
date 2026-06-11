// ═══════════════════════════════════════════════════════════════
// Profile Screen — Enhanced with Stats, Achievements, Advanced Settings
// Real-time data integration with gamification
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../core/widgets/subscription_widget.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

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
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(mobileAuthProvider);
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Profile header
                StaggeredAnimation(
                  index: 0,
                  totalItems: 4,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: MobileColors.darkSurface2,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: MobileColors.primary,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: MobileColors.primary.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 20,
                                spreadRadius: -4,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              user?.initials ?? 'U',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF051424),
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user?.fullName ?? '',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? '',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText2,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: MobileColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            user?.isTrainer == true
                                ? l10n.trainer
                                : l10n.trainee,
                            style: GoogleFonts.inter(
                              color: MobileColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // User Stats
                _UserStatsCard(userId: user?.id ?? ''),
                const SizedBox(height: 24),

                // Achievements
                _AchievementsCard(),
                const SizedBox(height: 24),

                // Current Plan / Subscription
                SubscriptionWidget(
                  subscription: _getSampleSubscription(),
                  l10n: l10n,
                  onUpgrade: () {},
                  onRenew: () {},
                ),
                const SizedBox(height: 24),

                // Settings
                StaggeredAnimation(
                  index: 1,
                  totalItems: 4,
                  child: Text(
                    l10n.settings,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                StaggeredAnimation(
                  index: 2,
                  totalItems: 4,
                  child: _SettingItem(
                    icon: Icons.dark_mode_rounded,
                    label: l10n.darkMode,
                    trailing: Switch(
                      value: ref.watch(mobileDarkProvider),
                      onChanged: (_) {
                        HapticHelper.medium();
                        ref.read(mobileDarkProvider.notifier).toggle();
                      },
                      activeColor: MobileColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                StaggeredAnimation(
                  index: 3,
                  totalItems: 4,
                  child: _SettingItem(
                    icon: Icons.language_rounded,
                    label: l10n.language,
                    trailing: PopupMenuButton<AppLocale>(
                      initialValue: currentLocale,
                      onSelected: (locale) {
                        HapticHelper.medium();
                        ref.read(localeProvider.notifier).setLocale(locale);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: AppLocale.en,
                          child: Text('English', style: GoogleFonts.inter()),
                        ),
                        PopupMenuItem(
                          value: AppLocale.es,
                          child: Text('Español', style: GoogleFonts.inter()),
                        ),
                      ],
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentLocale == AppLocale.es
                                ? 'Español'
                                : 'English',
                            style: GoogleFonts.inter(
                              color: MobileColors.darkText2,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: MobileColors.darkText3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                StaggeredAnimation(
                  index: 4,
                  totalItems: 9,
                  child: _SettingItem(
                    icon: Icons.notifications_rounded,
                    label: l10n.notifications,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: MobileColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '3',
                        style: GoogleFonts.inter(
                          color: MobileColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                StaggeredAnimation(
                  index: 5,
                  totalItems: 9,
                  child: _SettingItem(
                    icon: Icons.security_rounded,
                    label: l10n.privacySecurity,
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: MobileColors.darkText3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                StaggeredAnimation(
                  index: 6,
                  totalItems: 9,
                  child: _SettingItem(
                    icon: Icons.help_rounded,
                    label: l10n.helpSupport,
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: MobileColors.darkText3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                StaggeredAnimation(
                  index: 7,
                  totalItems: 9,
                  child: _SettingItem(
                    icon: Icons.info_rounded,
                    label: l10n.about,
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: MobileColors.darkText3,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Logout
                StaggeredAnimation(
                  index: 8,
                  totalItems: 9,
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticHelper.medium();
                        ref.read(mobileAuthProvider.notifier).logout();
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l10n.logout),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: MobileColors.danger,
                        side: const BorderSide(color: MobileColors.danger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  l10n.demoVersion,
                  style: GoogleFonts.inter(
                    color: MobileColors.darkText3,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;

  const _SettingItem({required this.icon, required this.label, this.trailing});

  @override
  Widget build(BuildContext context) {
    return AnimatedTapCard(
      onTap: trailing != null
          ? null
          : () {
              HapticHelper.light();
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: MobileColors.darkBorder.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: MobileColors.darkText2),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

// ─── User Stats Card ─────────────────────────────────────
class _UserStatsCard extends ConsumerWidget {
  final String userId;
  const _UserStatsCard({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider(userId));

    return analyticsAsync.when(
      loading: () => SkeletonCard(height: 120),
      error: (_, __) => const SizedBox(),
      data: (analytics) {
        final totalWorkouts = analytics.length;
        final totalCalories = analytics.fold<int>(
          0,
          (sum, a) => sum + (a.calories ?? 0),
        );
        final totalDuration = analytics.fold<int>(
          0,
          (sum, a) => sum + (a.durationMinutes ?? 0),
        );
        final totalHours = (totalDuration / 60).floor();

        return GlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Stats',
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatItem(
                    icon: Icons.fitness_center_rounded,
                    value: totalWorkouts.toString(),
                    label: 'Workouts',
                    color: MobileColors.primary,
                  ),
                  const SizedBox(width: 16),
                  _StatItem(
                    icon: Icons.local_fire_department_rounded,
                    value: '${(totalCalories / 1000).toStringAsFixed(1)}k',
                    label: 'Calories',
                    color: MobileColors.success,
                  ),
                  const SizedBox(width: 16),
                  _StatItem(
                    icon: Icons.timer_rounded,
                    value: '${totalHours}h',
                    label: 'Hours',
                    color: MobileColors.info,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface3,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Achievements Card ─────────────────────────────────
class _AchievementsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Achievements',
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: MobileColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '5/12',
                  style: GoogleFonts.inter(
                    color: MobileColors.warning,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _AchievementBadge(
                icon: Icons.emoji_events_rounded,
                title: 'First Workout',
                unlocked: true,
              ),
              const SizedBox(width: 12),
              _AchievementBadge(
                icon: Icons.local_fire_department_rounded,
                title: '7 Day Streak',
                unlocked: true,
              ),
              const SizedBox(width: 12),
              _AchievementBadge(
                icon: Icons.star_rounded,
                title: '100 Workouts',
                unlocked: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AchievementBadge extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool unlocked;
  const _AchievementBadge({
    required this.icon,
    required this.title,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: unlocked
              ? MobileColors.warning.withValues(alpha: 0.15)
              : MobileColors.darkSurface3,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: unlocked
                ? MobileColors.warning.withValues(alpha: 0.3)
                : MobileColors.darkBorder.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: unlocked ? MobileColors.warning : MobileColors.darkText3,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                color: unlocked
                    ? MobileColors.darkText
                    : MobileColors.darkText3,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

Subscription _getSampleSubscription() {
  final now = DateTime.now();
  return Subscription(
    id: 'sub_001',
    memberId: 'sample',
    type: SubscriptionType.premium,
    startDate: now.subtract(const Duration(days: 30)),
    endDate: now.add(const Duration(days: 335)),
    monthlyPrice: 99.0,
    sessionsPerMonth: 16,
    features: [
      'Unlimited gym access',
      'Group fitness classes',
      'Personal trainer (2 sessions/month)',
      'Locker room access',
      'Nutrition consultation',
    ],
    status: 'active',
    trainerIncluded: true,
    totalPTSessions: 8,
    usedPTSessions: 3,
    assignedTrainerId: 'coach_001',
    raw: {},
  );
}
