import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/config/theme.dart';
import '../../core/config/cinematic_theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/member.dart';
import '../../core/models/purchase.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/export_service.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/export_bar.dart';
import '../../core/widgets/cinematic_lighting.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final membersAsync = ref.watch(membersProvider);
    final purchasesAsync = ref.watch(purchasesProvider);
    final coachesAsync = ref.watch(coachesProvider);
    final licenseAsync = ref.watch(activeLicenseProvider);
    final isDark = ref.watch(isDarkProvider);
    final selectedBranch = ref.watch(selectedBranchProvider);
    final screenW = MediaQuery.of(context).size.width;
    final isCompact = screenW < 900;
    
    // RBAC: Determine user's accessible branches
    String userBranch = currentUser?.branch ?? '';
    bool canViewAllBranches = currentUser?.isSuperAdmin == true || currentUser?.isDeveloper == true;
    bool canViewBranchOnly = currentUser?.isAdmin == true || currentUser?.isReceptionist == true || currentUser?.isTrainer == true;
    
    // Filter branches based on role
    List<String> accessibleBranches = canViewAllBranches 
        ? ['All Branches', ...branches]
        : canViewBranchOnly 
            ? [userBranch]
            : ['All Branches'];
    
    // Auto-select user's branch if not Super Admin
    String effectiveSelectedBranch = selectedBranch;
    if (canViewBranchOnly && (selectedBranch == 'All Branches' || !branches.contains(selectedBranch))) {
      effectiveSelectedBranch = userBranch;
    }

    final isMobile = ResponsiveBuilder.isMobile(context);

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.dashboard,
      autoStart: true,
      child: CinematicLighting(
        primaryColor: CinematicColors.neonCyan,
        secondaryColor: CinematicColors.neonPurple,
        enableParticles: false,
        enableOrbLighting: false,
        child: Container(
          color: isDark ? CinematicColors.cinematicBg : CinematicColors.cinematicLightBg,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Dashboard',
                  icon: Icons.dashboard_rounded,
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    const OnboardingHelpButton(tutorial: OnboardingTutorial.dashboard),
                  if (canViewAllBranches)
                    _BranchFilter(selectedBranch: effectiveSelectedBranch, branches: accessibleBranches, ref: ref),
                  if (canViewBranchOnly)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: CinematicColors.neonPurple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: CinematicColors.neonPurple.withValues(alpha: 0.3)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.location_on_rounded, size: 14, color: CinematicColors.neonPurple),
                        const SizedBox(width: 6),
                        Text(userBranch, style: GoogleFonts.outfit(color: CinematicColors.neonPurple, fontSize: 11, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  const SizedBox(width: 12),
                  GlassmorphismContainer(
                    opacity: 0.1,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: CinematicColors.neonCyan, borderRadius: BorderRadius.circular(4), boxShadow: CinematicColors.neonGlowSm(CinematicColors.neonCyan))),
                      const SizedBox(width: 8),
                      Text('LIVE', style: GoogleFonts.outfit(color: CinematicColors.neonCyan, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 28),
              membersAsync.when(
                data: (List<Member> members) {
                  final purchases = purchasesAsync.valueOrNull ?? [];
                  final coaches = coachesAsync.valueOrNull ?? [];
                  final license = licenseAsync.valueOrNull;

                  final filteredMembers = effectiveSelectedBranch == 'All Branches'
                      ? members
                      : members.where((m) => m.branch == effectiveSelectedBranch).toList();
                  final filteredPurchases = effectiveSelectedBranch == 'All Branches'
                      ? purchases
                      : purchases.where((p) => p.branch == effectiveSelectedBranch).toList();

                  final active = filteredMembers.where((m) => m.status == 'active').length;
                  final revenue = filteredPurchases.fold<double>(0, (sum, p) => sum + p.amount);

                  return Column(
                    children: [
                      ResponsiveBuilder(
                        mobile: Column(
                          children: [
                            KpiCard(title: 'Active Members', value: '$active', subtitle: 'of ${filteredMembers.length} total', color: CinematicColors.neonCyan, icon: Icons.people_rounded),
                            const SizedBox(height: 12),
                            KpiCard(title: 'Coaches', value: '${coaches.length}', subtitle: '${branches.length} branches', color: CinematicColors.neonBlue, icon: Icons.school_rounded),
                            const SizedBox(height: 12),
                            KpiCard(title: 'Revenue', value: 'G\$${_fmt(revenue)}', subtitle: '${filteredPurchases.length} transactions', color: CinematicColors.neonPurple, icon: Icons.trending_up_rounded),
                            const SizedBox(height: 12),
                            KpiCard(title: 'License', value: license != null ? 'Active' : 'None', subtitle: license?.licenseType ?? 'No license', color: license != null ? CinematicColors.neonOrange : CinematicColors.neonPink, icon: Icons.verified_rounded),
                          ],
                        ),
                        tablet: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: KpiCard(title: 'Active Members', value: '$active', subtitle: 'of ${filteredMembers.length} total', color: CinematicColors.neonCyan, icon: Icons.people_rounded)),
                                const SizedBox(width: 12),
                                Expanded(child: KpiCard(title: 'Coaches', value: '${coaches.length}', subtitle: '${branches.length} branches', color: CinematicColors.neonBlue, icon: Icons.school_rounded)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: KpiCard(title: 'Revenue', value: 'G\$${_fmt(revenue)}', subtitle: '${filteredPurchases.length} transactions', color: CinematicColors.neonPurple, icon: Icons.trending_up_rounded)),
                                const SizedBox(width: 12),
                                Expanded(child: KpiCard(title: 'License', value: license != null ? 'Active' : 'None', subtitle: license?.licenseType ?? 'No license', color: license != null ? CinematicColors.neonOrange : CinematicColors.neonPink, icon: Icons.verified_rounded)),
                              ],
                            ),
                          ],
                        ),
                        desktop: Row(
                          children: [
                            Expanded(child: KpiCard(title: 'Active Members', value: '$active', subtitle: 'of ${filteredMembers.length} total', color: CinematicColors.neonCyan, icon: Icons.people_rounded)),
                            const SizedBox(width: 16),
                            Expanded(child: KpiCard(title: 'Coaches', value: '${coaches.length}', subtitle: '${branches.length} branches', color: CinematicColors.neonBlue, icon: Icons.school_rounded)),
                            const SizedBox(width: 16),
                            Expanded(child: KpiCard(title: 'Revenue', value: 'G\$${_fmt(revenue)}', subtitle: '${filteredPurchases.length} transactions', color: CinematicColors.neonPurple, icon: Icons.trending_up_rounded)),
                            const SizedBox(width: 16),
                            Expanded(child: KpiCard(title: 'License', value: license != null ? 'Active' : 'None', subtitle: license?.licenseType ?? 'No license', color: license != null ? CinematicColors.neonOrange : CinematicColors.neonPink, icon: Icons.verified_rounded)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Charts row
                      if (isCompact) ...[
                        _RevenueChart(purchases: filteredPurchases, isDark: isDark),
                        const SizedBox(height: 24),
                        _BranchChart(members: filteredMembers, isDark: isDark),
                      ] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _RevenueChart(purchases: filteredPurchases, isDark: isDark)),
                            const SizedBox(width: 24),
                            Expanded(flex: 2, child: _BranchChart(members: filteredMembers, isDark: isDark)),
                          ],
                        ),

                      const SizedBox(height: 24),

                      if (isCompact) ...[
                        _MemberStatusChart(members: filteredMembers, isDark: isDark),
                        const SizedBox(height: 24),
                        _TopCategoriesChart(purchases: filteredPurchases, isDark: isDark),
                      ] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: _MemberStatusChart(members: filteredMembers, isDark: isDark)),
                            const SizedBox(width: 24),
                            Expanded(flex: 3, child: _TopCategoriesChart(purchases: filteredPurchases, isDark: isDark)),
                          ],
                        ),
                    ],
                  );
                },
                loading: () => const ScreenSkeleton(kpiCount: 4),
                error: (e, _) => StateWidget(
                  type: StateType.error,
                  message: 'Failed to load dashboard data',
                  subMessage: 'Please check your connection and try again.',
                  onRetry: () {
                    refreshMembers(ref);
                    refreshPurchases(ref);
                    refreshCoaches(ref);
                  },
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: SectionHeader(
                      title: 'Recent Purchases',
                      icon: Icons.shopping_bag_rounded,
                      trailing: Text('Last 8 transactions', style: GoogleFonts.outfit(color: isDark ? CinematicColors.cinematicDarkText3 : CinematicColors.cinematicLightText3, fontSize: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              purchasesAsync.when(
                data: (List<Purchase> purchases) {
                  final sorted = List<Purchase>.from(purchases)..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));
                  final recent = sorted.take(8).toList();
                  if (recent.isEmpty) {
                    return _buildEmptyState(isDark, 'No recent purchases', 'Purchase data will appear here once transactions are recorded.');
                  }
                  return AppTable(
                    columns: const [
                      ('it', 'Item', 160), ('bc', 'Barcode', 120), ('sl', 'Seller', 120),
                      ('amt', 'G\$', 100), ('pm', 'Method', 80), ('dt', 'Date', 100),
                    ],
                    rows: recent.map((r) => <String>[
                      r.itemName, r.barcode, r.sellerName, 'G\$${_fmt(r.amount)}',
                      r.paymentMethod.substring(0, r.paymentMethod.length > 6 ? 6 : r.paymentMethod.length),
                      r.purchasedAt.substring(0, r.purchasedAt.length > 10 ? 10 : r.purchasedAt.length),
                    ]).toList(),
                    maxRows: 8,
                  );
                },
                loading: () => const TableSkeleton(rows: 6, columns: 6),
                error: (e, _) => StateWidget(
                  type: StateType.error,
                  message: 'Failed to load purchases',
                  onRetry: () => refreshPurchases(ref),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  String _fmt(double n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }

  Widget _buildEmptyState(bool isDark, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.5),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: isDark ? AppColors.darkText3 : AppColors.lightText3),
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.inter(
            color: isDark ? AppColors.darkText : AppColors.lightText,
            fontSize: 15, fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 6),
          Text(subtitle, style: GoogleFonts.inter(
            color: isDark ? AppColors.darkText3 : AppColors.lightText3,
            fontSize: 12,
          ), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// BRANCH FILTER
// ═══════════════════════════════════════════════════
class _BranchFilter extends StatelessWidget {
  final String selectedBranch;
  final List<String> branches;
  final WidgetRef ref;

  const _BranchFilter({required this.selectedBranch, required this.branches, required this.ref});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: DropdownButton<String>(
        value: selectedBranch,
        underline: const SizedBox.shrink(),
        isDense: true,
        icon: Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: isDark ? AppColors.darkText3 : AppColors.lightText3),
        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkText : AppColors.lightText),
        items: branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
        onChanged: (v) => ref.read(selectedBranchProvider.notifier).state = v ?? branches.first,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// REVENUE CHART (Line)
// ═══════════════════════════════════════════════════
class _RevenueChart extends StatelessWidget {
  final List<Purchase> purchases;
  final bool isDark;

  const _RevenueChart({required this.purchases, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;

    // Group purchases by date (last 7 days)
    final now = DateTime.now();
    final dailyRevenue = <String, double>{};
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = '${date.day}/${date.month}';
      dailyRevenue[key] = 0;
    }

    for (final p in purchases) {
      try {
        final date = DateTime.parse(p.purchasedAt);
        final key = '${date.day}/${date.month}';
        if (dailyRevenue.containsKey(key)) {
          dailyRevenue[key] = dailyRevenue[key]! + p.amount;
        }
      } catch (_) {}
    }

    final spots = <FlSpot>[];
    int idx = 0;
    for (final entry in dailyRevenue.entries) {
      spots.add(FlSpot(idx.toDouble(), entry.value));
      idx++;
    }

    final maxY = spots.isEmpty ? 0.0 : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Text('Revenue Trend', style: GoogleFonts.inter(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('Last 7 days', style: GoogleFonts.inter(color: textColor3, fontSize: 10)),
        ]),
        const SizedBox(height: 20),
        SizedBox(
          height: 180,
          child: spots.isEmpty
              ? Center(child: Text('No data', style: GoogleFonts.inter(color: textColor3, fontSize: 12)))
              : LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY > 0 ? maxY * 1.2 : 100,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxY > 0 ? maxY / 4 : 25,
                      getDrawingHorizontalLine: (v) => FlLine(color: borderColor.withValues(alpha: 0.3), strokeWidth: 0.5),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          interval: 1,
                          getTitlesWidget: (v, _) {
                            final keys = dailyRevenue.keys.toList();
                            final i = v.toInt();
                            if (i < 0 || i >= keys.length) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(keys[i], style: GoogleFonts.inter(color: textColor3, fontSize: 9)),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        curveSmoothness: 0.3,
                        color: AppColors.accent,
                        barWidth: 2.5,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (s, __, ___, ____) => FlDotCirclePainter(
                            radius: 3, color: AppColors.accent, strokeWidth: 1.5, strokeColor: cardColor,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            colors: [AppColors.accent.withValues(alpha: 0.2), AppColors.accent.withValues(alpha: 0.0)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════
// BRANCH CHART (Pie)
// ═══════════════════════════════════════════════════
class _BranchChart extends StatelessWidget {
  final List<Member> members;
  final bool isDark;

  const _BranchChart({required this.members, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;

    final branchCounts = <String, int>{};
    for (final b in branches) {
      branchCounts[b] = members.where((m) => m.branch == b).length;
    }
    final colors = [AppColors.accent, AppColors.blue, AppColors.purple, AppColors.warm];
    final total = members.length.toDouble();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Text('By Branch', style: GoogleFonts.inter(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: total == 0
              ? Center(child: Text('No data', style: GoogleFonts.inter(color: textColor3, fontSize: 12)))
              : Row(
                  children: [
                    SizedBox(
                      width: 140, height: 140,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 35,
                          sections: List.generate(branchCounts.length, (i) {
                            final entry = branchCounts.entries.elementAt(i);
                            final pct = total > 0 ? (entry.value / total * 100) : 0.0;
                            return PieChartSectionData(
                              value: entry.value.toDouble(),
                              color: colors[i % colors.length],
                              radius: 30,
                              title: '${pct.round()}%',
                              titleStyle: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(branchCounts.length, (i) {
                          final entry = branchCounts.entries.elementAt(i);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(children: [
                              Container(width: 8, height: 8, decoration: BoxDecoration(color: colors[i % colors.length], borderRadius: BorderRadius.circular(2))),
                              const SizedBox(width: 6),
                              Expanded(child: Text(entry.key, style: GoogleFonts.inter(color: textColor3, fontSize: 10))),
                              Text('${entry.value}', style: GoogleFonts.inter(color: textColor, fontSize: 11, fontWeight: FontWeight.w600)),
                            ]),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════
// MEMBER STATUS CHART (Bar)
// ═══════════════════════════════════════════════════
class _MemberStatusChart extends StatelessWidget {
  final List<Member> members;
  final bool isDark;

  const _MemberStatusChart({required this.members, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;

    final statusCounts = <String, int>{};
    for (final m in members) {
      statusCounts[m.status] = (statusCounts[m.status] ?? 0) + 1;
    }
    final statusColors = {
      'active': AppColors.accent,
      'inactive': AppColors.warm,
      'frozen': AppColors.blue,
      'expired': AppColors.red,
    };
    final maxCount = statusCounts.isEmpty ? 0 : statusCounts.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(gradient: AppColors.blueGradient, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Text('Member Status', style: GoogleFonts.inter(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 16),
        ...statusCounts.entries.map((e) {
          final clr = statusColors[e.key] ?? AppColors.darkText3;
          final pct = maxCount > 0 ? e.value / maxCount : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(e.key.toUpperCase(), style: GoogleFonts.inter(color: textColor3, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                const Spacer(),
                Text('${e.value}', style: GoogleFonts.inter(color: clr, fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(value: pct, minHeight: 6, backgroundColor: borderColor.withValues(alpha: 0.3), valueColor: AlwaysStoppedAnimation(clr)),
              ),
            ]),
          );
        }),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════
// TOP CATEGORIES CHART (Horizontal Bar)
// ═══════════════════════════════════════════════════
class _TopCategoriesChart extends StatelessWidget {
  final List<Purchase> purchases;
  final bool isDark;

  const _TopCategoriesChart({required this.purchases, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;

    final catRevenue = <String, double>{};
    for (final p in purchases) {
      final cat = p.category.isEmpty ? 'Other' : p.category;
      catRevenue[cat] = (catRevenue[cat] ?? 0) + p.amount;
    }
    final sorted = catRevenue.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top5 = sorted.take(5).toList();
    final maxVal = top5.isEmpty ? 0.0 : top5.first.value;
    final colors = [AppColors.accent, AppColors.blue, AppColors.purple, AppColors.warm, AppColors.accent2];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Text('Top Categories', style: GoogleFonts.inter(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 16),
        ...top5.asMap().entries.map((e) {
          final cat = e.value;
          final clr = colors[e.key % colors.length];
          final pct = maxVal > 0 ? cat.value / maxVal : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              SizedBox(width: 80, child: Text(cat.key, style: GoogleFonts.inter(color: textColor3, fontSize: 11), overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: borderColor.withValues(alpha: 0.3), valueColor: AlwaysStoppedAnimation(clr)),
                ),
              ),
              const SizedBox(width: 8),
              Text('G\$${_fmt(cat.value)}', style: GoogleFonts.inter(color: clr, fontSize: 11, fontWeight: FontWeight.w700)),
            ]),
          );
        }),
      ]),
    );
  }

  String _fmt(double n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }
}
