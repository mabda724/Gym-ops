import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';
import '../auth/premium_login_screen.dart';
import '../home/premium_dashboard_theme.dart';
import '../home/premium_glass_widgets.dart' as premium;

class PremiumProfileScreen extends ConsumerStatefulWidget {
  const PremiumProfileScreen({super.key});

  @override
  ConsumerState<PremiumProfileScreen> createState() => _PremiumProfileScreenState();
}

class _PremiumProfileScreenState extends ConsumerState<PremiumProfileScreen>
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: PremiumDashboardColors.bgGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Profile header with glassmorphism
                  premium.GlassCard(
                    borderRadius: 32,
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        // Avatar with glow
                        premium.NeonGlowContainer(
                          glowColor: PremiumDashboardColors.purplePrimary,
                          blurRadius: 25,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: PremiumDashboardColors.purpleNeonGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: PremiumDashboardColors.purplePrimary.withOpacity(0.5),
                                  blurRadius: 30,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                user?.initials ?? 'U',
                                style: GoogleFonts.spaceGrotesk(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Name
                        Text(
                          user?.fullName ?? 'User',
                          style: PremiumDashboardTextStyles.titleLarge.copyWith(
                            fontSize: 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Email
                        Text(
                          user?.email ?? '',
                          style: PremiumDashboardTextStyles.cardSubtitle,
                        ),
                        const SizedBox(height: 12),
                        // Role badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                PremiumDashboardColors.purplePrimary.withOpacity(0.2),
                                PremiumDashboardColors.tealPrimary.withOpacity(0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: PremiumDashboardColors.purplePrimary.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            user?.isTrainer == true ? l10n.trainer : l10n.trainee,
                            style: GoogleFonts.outfit(
                              color: PremiumDashboardColors.purplePrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats cards
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.fitness_center_rounded,
                          label: 'Workouts',
                          value: '124',
                          color: PremiumDashboardColors.purplePrimary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          label: 'Calories',
                          value: '45.2K',
                          color: PremiumDashboardColors.orangeAccent,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.schedule_rounded,
                          label: 'Hours',
                          value: '186',
                          color: PremiumDashboardColors.tealPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Settings section
                  _buildSettingsSection(l10n, currentLocale),
                  const SizedBox(height: 24),

                  // Logout button
                  GestureDetector(
                    onTap: () async {
                      HapticHelper.heavy();
                      await ref.read(mobileAuthProvider.notifier).logout();
                      if (mounted) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const PremiumLoginScreen(),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.red.withOpacity(0.8),
                            Colors.red.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Logout',
                            style: GoogleFonts.spaceGrotesk(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsSection(AppLocalizations l10n, AppLocale currentLocale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settings,
          style: PremiumDashboardTextStyles.cardTitle.copyWith(
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 16),
        
        premium.GlassCard(
          borderRadius: 24,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SettingTile(
                icon: Icons.dark_mode_rounded,
                label: l10n.darkMode,
                trailing: Switch(
                  value: ref.watch(mobileDarkProvider),
                  onChanged: (_) {
                    HapticHelper.medium();
                    ref.read(mobileDarkProvider.notifier).toggle();
                  },
                  activeColor: PremiumDashboardColors.purplePrimary,
                ),
              ),
              const Divider(height: 1),
              _SettingTile(
                icon: Icons.language_rounded,
                label: l10n.language,
                trailing: DropdownButtonHideUnderline(
                  child: DropdownButton<AppLocale>(
                    value: currentLocale,
                    dropdownColor: PremiumDashboardColors.bgGradientEnd,
                    style: GoogleFonts.outfit(
                      color: PremiumDashboardColors.textSecondary,
                      fontSize: 14,
                    ),
                    iconEnabledColor: PremiumDashboardColors.purplePrimary,
                    items: const [
                      DropdownMenuItem(
                        value: AppLocale.en,
                        child: Text('English'),
                      ),
                      DropdownMenuItem(
                        value: AppLocale.es,
                        child: Text('Español'),
                      ),
                    ],
                    onChanged: (locale) {
                      if (locale != null) {
                        HapticHelper.medium();
                        ref.read(localeProvider.notifier).setLocale(locale);
                      }
                    },
                  ),
                ),
              ),
              const Divider(height: 1),
              _SettingTile(
                icon: Icons.notifications_rounded,
                label: 'Notifications',
                trailing: Switch(
                  value: true,
                  onChanged: (_) {},
                  activeColor: PremiumDashboardColors.purplePrimary,
                ),
              ),
              const Divider(height: 1),
              _SettingTile(
                icon: Icons.security_rounded,
                label: 'Privacy',
                onTap: () {},
              ),
              const Divider(height: 1),
              _SettingTile(
                icon: Icons.info_rounded,
                label: 'About',
                onTap: () {},
              ),
            ],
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
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.8),
                  color.withOpacity(0.4),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              color: PremiumDashboardColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: PremiumDashboardColors.glassOverlayLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: PremiumDashboardColors.purplePrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.outfit(
                  color: PremiumDashboardColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailing != null) trailing!,
            if (trailing == null)
              Icon(
                Icons.chevron_right_rounded,
                color: PremiumDashboardColors.textSecondary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
