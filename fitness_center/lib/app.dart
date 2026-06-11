import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/theme.dart';
import 'core/config/cinematic_theme.dart';
import 'core/config/constants.dart';
import 'core/providers.dart';
import 'features/auth/cinematic_login_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/members/members_screen.dart';
import 'features/subscriptions/subscriptions_screen.dart';
import 'features/coaches/coaches_screen.dart';
import 'features/schedule/schedule_screen.dart';
import 'features/purchases/purchases_screen.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/insights/insights_screen.dart';
import 'features/users/users_screen.dart';
import 'features/licensing/licensing_screen.dart';
import 'features/access_control/access_screen.dart';
import 'features/security/security_screen.dart';
import 'features/email/email_screen.dart';
import 'features/pos/pos_screen.dart';
import 'features/branches/branches_screen.dart';
import 'features/sessions/sessions_screen.dart';
import 'features/permissions/permissions_screen.dart';
import 'responsive/responsive_layout.dart';
import 'core/widgets/search_overlay.dart';
import 'core/widgets/mobile_bottom_nav.dart';
import 'core/widgets/offline_indicator.dart';

// Sidebar expanded state
final sidebarExpandedProvider = StateProvider<bool>((ref) => false);

Future<bool> loadTheme() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isDark') ?? true;
  } catch (_) {
    return true;
  }
}

Future<void> saveTheme(bool isDark) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDark);
  } catch (_) {}
}

class FitnessCenterApp extends ConsumerStatefulWidget {
  const FitnessCenterApp({super.key});

  @override
  ConsumerState<FitnessCenterApp> createState() => _FitnessCenterAppState();
}

class _FitnessCenterAppState extends ConsumerState<FitnessCenterApp> {
  bool _themeLoaded = false;

  @override
  void initState() {
    super.initState();
    _initTheme();
  }

  Future<void> _initTheme() async {
    final isDark = await loadTheme();
    ref.read(isDarkProvider.notifier).state = isDark;
    setState(() => _themeLoaded = true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);
    final user = ref.watch(currentUserProvider);
    ref.listen<bool>(isDarkProvider, (_, next) => saveTheme(next));

    if (!_themeLoaded) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: isDark ? CinematicTheme.dark() : CinematicTheme.light(),
      home: user == null ? const CinematicLoginScreen() : const SearchShortcutHandler(child: MainShell()),
    );
  }
}

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPage = ref.watch(currentPageProvider);
    final screenW = MediaQuery.of(context).size.width;
    final isMobile = screenW < 768;

    return ResponsiveLayout(
      sidebar: const AppSidebar(),
      child: Column(
        children: [
          const OfflineIndicator(),
          Expanded(child: _buildPage(currentPage)),
          if (isMobile) const MobileBottomNav(),
        ],
      ),
    );
  }

  Widget _buildPage(String key) {
    switch (key) {
      case 'dashboard': return const DashboardScreen();
      case 'members': return const MembersScreen();
      case 'subscriptions': return const SubscriptionsScreen();
      case 'coaches': return const CoachesScreen();
      case 'schedule': return const ScheduleScreen();
      case 'purchases': return const PurchasesScreen();
      case 'pos': return const POSScreen();
      case 'sessions': return const SessionsScreen();
      case 'branches': return const BranchesScreen();
      case 'analytics': return const AnalyticsScreen();
      case 'insights': return const InsightsScreen();
      case 'users': return const UsersScreen();
      case 'permissions': return const PermissionsScreen();
      case 'licensing': return const LicensingScreen();
      case 'access': return const AccessScreen();
      case 'security': return const SecurityScreen();
      case 'email': return const EmailScreen();
      default: return const DashboardScreen();
    }
  }
}

// ═══════════════════════════════════════════════════
// EXPANDABLE SIDEBAR
// ═══════════════════════════════════════════════════
class AppSidebar extends ConsumerWidget {
  const AppSidebar({super.key});

  static const _navItems = [
    {'label': 'Dashboard', 'key': 'dashboard'},
    {'label': 'Members', 'key': 'members'},
    {'label': 'Subscriptions', 'key': 'subscriptions'},
    {'label': 'Coaches', 'key': 'coaches'},
    {'label': 'Schedule', 'key': 'schedule'},
    {'label': 'Purchases', 'key': 'purchases'},
    {'label': 'POS', 'key': 'pos'},
    {'label': 'Sessions', 'key': 'sessions'},
    {'label': 'Branches', 'key': 'branches'},
    {'label': 'Analytics', 'key': 'analytics'},
    {'label': 'AI Insights', 'key': 'insights'},
    {'label': 'Users', 'key': 'users'},
    {'label': 'Permissions', 'key': 'permissions'},
    {'label': 'License', 'key': 'licensing'},
    {'label': 'Access Control', 'key': 'access'},
    {'label': 'Security', 'key': 'security'},
    {'label': 'Email Reports', 'key': 'email'},
  ];

  static const _navSections = {
    'COMMAND': ['dashboard', 'members', 'subscriptions'],
    'TRAINING': ['coaches', 'schedule', 'purchases', 'pos', 'sessions'],
    'INTEL': ['analytics', 'insights'],
    'SYSTEM': ['users', 'permissions', 'branches', 'licensing', 'access', 'security', 'email'],
  };

  static const _adminNavKeys = {'licensing', 'access', 'email', 'users'};

  static IconData _getIcon(String label) {
    switch (label) {
      case 'Dashboard': return Icons.dashboard_rounded;
      case 'Members': return Icons.people_rounded;
      case 'Subscriptions': return Icons.card_membership_rounded;
      case 'Coaches': return Icons.school_rounded;
      case 'Schedule': return Icons.calendar_month_rounded;
      case 'Purchases': return Icons.shopping_bag_rounded;
      case 'POS': return Icons.point_of_sale_rounded;
      case 'Sessions': return Icons.access_time_rounded;
      case 'Branches': return Icons.location_city_rounded;
      case 'Analytics': return Icons.bar_chart_rounded;
      case 'AI Insights': return Icons.psychology_rounded;
      case 'Users': return Icons.manage_accounts_rounded;
      case 'Permissions': return Icons.admin_panel_settings_rounded;
      case 'License': return Icons.verified_rounded;
      case 'Access Control': return Icons.lock_rounded;
      case 'Security': return Icons.shield_rounded;
      case 'Email Reports': return Icons.email_rounded;
      default: return Icons.circle;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPage = ref.watch(currentPageProvider);
    final user = ref.watch(currentUserProvider);
    final isDark = ref.watch(isDarkProvider);
    final isAdm = user?.isAdmin ?? false;
    final isMobile = MediaQuery.of(context).size.width < 768;
    final expanded = ref.watch(sidebarExpandedProvider);

    final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final bg2 = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accent = isDark ? AppColors.accent : const Color(0xFF00805A);
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final text2 = isDark ? AppColors.darkText2 : AppColors.lightText2;
    final text3 = isDark ? AppColors.darkText3 : AppColors.lightText3;

    if (isMobile) {
      return _MobileDrawer(
        currentPage: currentPage, user: user, isDark: isDark, isAdm: isAdm,
        bg: bg, bg2: bg2, border: border, accent: accent,
        text: text, text2: text2, text3: text3, ref: ref,
      );
    }

    final sidebarWidth = expanded ? 220.0 : 72.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      width: sidebarWidth,
      decoration: BoxDecoration(
        color: bg,
        border: Border(right: BorderSide(color: border.withValues(alpha: 0.3), width: 0.5)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Logo + Toggle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: expanded ? 16 : 8),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(12), boxShadow: AppColors.glowShadowSm(accent)),
                  child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 20),
                ),
                if (expanded) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(appName, style: GoogleFonts.spaceGrotesk(color: text, fontSize: 14, fontWeight: FontWeight.w700)),
                        Text('v$appVersion', style: GoogleFonts.inter(color: text3, fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Expand/Collapse toggle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: expanded ? 16 : 8),
            child: GestureDetector(
              onTap: () => ref.read(sidebarExpandedProvider.notifier).state = !expanded,
              child: Container(
                width: double.infinity,
                height: 32,
                decoration: BoxDecoration(
                  color: bg2,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: border.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedRotation(
                      turns: expanded ? 0 : 0.5,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(Icons.chevron_left_rounded, size: 16, color: text3),
                    ),
                    if (expanded) ...[
                      const SizedBox(width: 4),
                      Text('Collapse', style: GoogleFonts.inter(color: text3, fontSize: 10, fontWeight: FontWeight.w500)),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Search
          if (!expanded)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: GestureDetector(
                onTap: () => showDialog(context: context, builder: (_) => const SearchOverlay()),
                child: Tooltip(
                  message: 'Search (Ctrl+K)',
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: bg2, borderRadius: BorderRadius.circular(12), border: Border.all(color: border.withValues(alpha: 0.3))),
                    child: Icon(Icons.search_rounded, size: 17, color: text3),
                  ),
                ),
              ),
            ),

          // Nav items
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 8, vertical: 8),
              child: Column(
                children: _navSections.entries.map((entry) {
                  return Column(
                    children: [
                      if (expanded)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 12, 0, 6),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(entry.key, style: GoogleFonts.inter(color: text3.withValues(alpha: 0.5), fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
                          ),
                        )
                      else
                        const SizedBox(height: 10),
                      ...entry.value.map((key) {
                        final item = _navItems.firstWhere((i) => i['key'] == key);
                        final isActive = key == currentPage;
                        final disabled = _adminNavKeys.contains(key) && !isAdm;

                        if (expanded) {
                          return _ExpandedNavItem(
                            icon: _getIcon(item['label']!),
                            label: item['label']!,
                            isActive: isActive,
                            isDisabled: disabled,
                            accent: accent, text: text, text2: text2, text3: text3, bg2: bg2,
                            onTap: disabled ? null : () => ref.read(currentPageProvider.notifier).state = key,
                          );
                        }

                        return _RailNavItem(
                          icon: _getIcon(item['label']!),
                          tooltip: item['label']!,
                          isActive: isActive,
                          isDisabled: disabled,
                          accent: accent, text3: text3, bg2: bg2,
                          onTap: disabled ? null : () => ref.read(currentPageProvider.notifier).state = key,
                        );
                      }),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),

          // Bottom section
          Container(margin: const EdgeInsets.symmetric(horizontal: 16), height: 1, color: border.withValues(alpha: 0.3)),
          const SizedBox(height: 10),

          // User + Logout
          Padding(
            padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 8),
            child: expanded
                ? _ExpandedUserSection(user: user, accent: accent, text: text, text3: text3, bg2: bg2, border: border, isDark: isDark, ref: ref)
                : _CollapsedUserSection(user: user, accent: accent, bg2: bg2, border: border, isDark: isDark, ref: ref),
          ),
          const SizedBox(height: 8),

          // Theme toggle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 8),
            child: GestureDetector(
              onTap: () => ref.read(isDarkProvider.notifier).state = !isDark,
              child: Container(
                width: double.infinity,
                height: 36,
                decoration: BoxDecoration(color: bg2, borderRadius: BorderRadius.circular(8), border: Border.all(color: border.withValues(alpha: 0.3))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 15, color: accent),
                    if (expanded) ...[
                      const SizedBox(width: 6),
                      Text(isDark ? 'Light Mode' : 'Dark Mode', style: GoogleFonts.inter(color: text3, fontSize: 10, fontWeight: FontWeight.w500)),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// EXPANDED NAV ITEM
// ═══════════════════════════════════════════════════
class _ExpandedNavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isDisabled;
  final Color accent, text, text2, text3, bg2;
  final VoidCallback? onTap;

  const _ExpandedNavItem({required this.icon, required this.label, required this.isActive, required this.isDisabled, required this.accent, required this.text, required this.text2, required this.text3, required this.bg2, this.onTap});

  @override
  State<_ExpandedNavItem> createState() => _ExpandedNavItemState();
}

class _ExpandedNavItemState extends State<_ExpandedNavItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isActive;
    final hovering = _hovering && !widget.isDisabled;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 38,
            decoration: BoxDecoration(
              color: active ? widget.accent.withValues(alpha: 0.12) : hovering ? widget.bg2.withValues(alpha: 0.8) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                Icon(widget.icon, size: 18, color: widget.isDisabled ? widget.text3.withValues(alpha: 0.2) : active ? widget.accent : hovering ? widget.accent.withValues(alpha: 0.7) : widget.text3),
                const SizedBox(width: 10),
                Expanded(child: Text(widget.label, style: GoogleFonts.inter(color: widget.isDisabled ? widget.text3.withValues(alpha: 0.2) : active ? widget.accent : widget.text2, fontSize: 12, fontWeight: active ? FontWeight.w600 : FontWeight.w400))),
                if (active)
                  Container(width: 4, height: 4, decoration: BoxDecoration(color: widget.accent, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// COLLAPSED RAIL NAV ITEM (unchanged)
// ═══════════════════════════════════════════════════
class _RailNavItem extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final bool isDisabled;
  final Color accent, text3, bg2;
  final VoidCallback? onTap;

  const _RailNavItem({required this.icon, required this.tooltip, required this.isActive, required this.isDisabled, required this.accent, required this.text3, required this.bg2, this.onTap});

  @override
  State<_RailNavItem> createState() => _RailNavItemState();
}

class _RailNavItemState extends State<_RailNavItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isActive;
    final hovering = _hovering && !widget.isDisabled;

    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovering = true),
          onExit: (_) => setState(() => _hovering = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: active ? widget.accent.withValues(alpha: 0.15) : hovering ? widget.bg2.withValues(alpha: 0.8) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: active ? [BoxShadow(color: widget.accent.withValues(alpha: 0.1), blurRadius: 8)] : [],
              ),
              child: Center(
                child: Icon(widget.icon, size: 19,
                  color: widget.isDisabled ? widget.text3.withValues(alpha: 0.2) : active ? widget.accent : hovering ? widget.accent.withValues(alpha: 0.7) : widget.text3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// EXPANDED USER SECTION (with logout)
// ═══════════════════════════════════════════════════
class _ExpandedUserSection extends StatelessWidget {
  final dynamic user;
  final Color accent, text, text3, bg2, border;
  final bool isDark;
  final WidgetRef ref;

  const _ExpandedUserSection({required this.user, required this.accent, required this.text, required this.text3, required this.bg2, required this.border, required this.isDark, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: bg2, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text((user?.fullName?.isNotEmpty == true ? user.fullName.substring(0, 1) : 'U').toUpperCase(), style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.fullName ?? '', style: GoogleFonts.inter(color: text, fontSize: 11, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                Text((user?.role ?? '').replaceAll('_', ' ').toUpperCase(), style: GoogleFonts.inter(color: text3, fontSize: 8, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              ref.read(currentUserProvider.notifier).state = null;
            },
            child: Tooltip(
              message: 'Logout',
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: Icon(Icons.logout_rounded, size: 14, color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// COLLAPSED USER SECTION (with logout)
// ═══════════════════════════════════════════════════
class _CollapsedUserSection extends StatelessWidget {
  final dynamic user;
  final Color accent, bg2, border;
  final bool isDark;
  final WidgetRef ref;

  const _CollapsedUserSection({required this.user, required this.accent, required this.bg2, required this.border, required this.isDark, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Tooltip(
          message: '${user?.fullName ?? ''} - Tap to logout',
          child: GestureDetector(
            onTap: () {
              ref.read(currentUserProvider.notifier).state = null;
            },
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text((user?.fullName ?? 'U').substring(0, 1).toUpperCase(), style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))),
            ),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => ref.read(currentUserProvider.notifier).state = null,
          child: Tooltip(
            message: 'Logout',
            child: Icon(Icons.logout_rounded, size: 16, color: Colors.red.withValues(alpha: 0.7)),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════
// MOBILE DRAWER
// ═══════════════════════════════════════════════════
class _MobileDrawer extends StatelessWidget {
  final String currentPage;
  final dynamic user;
  final bool isDark, isAdm;
  final Color bg, bg2, border, accent, text, text2, text3;
  final WidgetRef ref;

  const _MobileDrawer({required this.currentPage, required this.user, required this.isDark, required this.isAdm, required this.bg, required this.bg2, required this.border, required this.accent, required this.text, required this.text2, required this.text3, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 20)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(appName, style: GoogleFonts.spaceGrotesk(color: text, fontSize: 17, fontWeight: FontWeight.w700)),
                  Text('v$appVersion', style: GoogleFonts.inter(color: text3, fontSize: 10)),
                ])),
              ]),
            ),
            Container(margin: const EdgeInsets.symmetric(horizontal: 20), height: 1, color: border.withValues(alpha: 0.3)),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListTile(
                dense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: Icon(Icons.search_rounded, size: 18, color: text3),
                title: Text('Search...', style: GoogleFonts.inter(color: text3, fontSize: 13)),
                onTap: () { Navigator.of(context).pop(); showDialog(context: context, builder: (_) => const SearchOverlay()); },
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: AppSidebar._navSections.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.fromLTRB(8, 14, 0, 6), child: Text(entry.key, style: GoogleFonts.inter(color: text3, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.2))),
                      ...entry.value.map((key) {
                        final item = AppSidebar._navItems.firstWhere((i) => i['key'] == key);
                        final isActive = key == currentPage;
                        final disabled = AppSidebar._adminNavKeys.contains(key) && !isAdm;
                        return ListTile(
                          dense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                          leading: Icon(AppSidebar._getIcon(item['label']!), size: 18, color: disabled ? text3.withValues(alpha: 0.2) : isActive ? accent : text2),
                          title: Text(item['label']!, style: GoogleFonts.inter(color: disabled ? text3.withValues(alpha: 0.2) : isActive ? accent : text2, fontSize: 13, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400)),
                          onTap: disabled ? null : () { ref.read(currentPageProvider.notifier).state = key; Navigator.of(context).pop(); },
                        );
                      }),
                    ],
                  );
                }).toList(),
              ),
            ),

            // Logout in drawer
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: bg2, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                Container(width: 34, height: 34, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text((user?.fullName?.isNotEmpty == true ? user.fullName.substring(0, 1) : 'U').toUpperCase(), style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user?.fullName ?? '', style: GoogleFonts.inter(color: text, fontSize: 11, fontWeight: FontWeight.w600)),
                  Text((user?.role ?? '').replaceAll('_', ' ').toUpperCase(), style: GoogleFonts.inter(color: text3, fontSize: 8, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                ])),
                GestureDetector(
                  onTap: () => ref.read(currentUserProvider.notifier).state = null,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                    child: Icon(Icons.logout_rounded, size: 16, color: Colors.red),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
