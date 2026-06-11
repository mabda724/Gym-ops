// ═══════════════════════════════════════════════════════════════
// Activity Statistics — Real charts + real data from Supabase
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  String _selectedPeriod = 'All Time';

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
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);
    final trainingTypesAsync = ref.watch(trainingTypesProvider);
    final scheduleAsync = ref.watch(scheduleSessionsProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.statistics,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: MobileColors.darkSurface2,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedPeriod,
                      isDense: true,
                      underline: const SizedBox(),
                      dropdownColor: MobileColors.darkSurface2,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText,
                        fontSize: 12,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'All Time',
                          child: Text('All Time'),
                        ),
                        DropdownMenuItem(
                          value: 'This Month',
                          child: Text('This Month'),
                        ),
                        DropdownMenuItem(
                          value: 'This Week',
                          child: Text('This Week'),
                        ),
                      ],
                      onChanged: (v) {
                        setState(() => _selectedPeriod = v ?? 'All Time');
                        HapticHelper.light();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  ref.invalidate(trainingTypesProvider);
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
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // ── Bar Chart: Training Types Distribution ──
                        _SectionTitle(title: 'Training Types Distribution'),
                        const SizedBox(height: 12),
                        trainingTypesAsync.when(
                          loading: () => SkeletonCard(height: 220),
                          error: (e, _) => _ErrorCard(msg: l10n.error),
                          data: (types) {
                            if (types.isEmpty) return _EmptyCard(msg: 'No training types yet');
                            final Map<String, int> catCount = {};
                            for (final t in types) {
                              final cat = t.category ?? 'Other';
                              catCount[cat] = (catCount[cat] ?? 0) + 1;
                            }
                            final entries = catCount.entries.toList()
                              ..sort((a, b) => b.value.compareTo(a.value));
                            return _BarChartCard(entries: entries);
                          },
                        ),
                        const SizedBox(height: 24),

                        // ── Line Chart: Sessions Over Time ──
                        _SectionTitle(title: 'Sessions Overview'),
                        const SizedBox(height: 12),
                        scheduleAsync.when(
                          loading: () => SkeletonCard(height: 220),
                          error: (e, _) => _ErrorCard(msg: l10n.error),
                          data: (sessions) {
                            if (sessions.isEmpty) return _EmptyCard(msg: 'No sessions scheduled');
                            final Map<String, int> dayCount = {};
                            for (final s in sessions) {
                              final day = s.dayOfWeek ?? 'N/A';
                              dayCount[day] = (dayCount[day] ?? 0) + 1;
                            }
                            return _SessionsChart(dayCount: dayCount);
                          },
                        ),
                        const SizedBox(height: 24),

                        // ── Summary Cards Row ──
                        _SectionTitle(title: 'Quick Summary'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: trainingTypesAsync.when(
                                loading: () => SkeletonCard(height: 100),
                                error: (_, __) => const SizedBox(),
                                data: (types) => _SummaryCard(
                                  icon: Icons.fitness_center_rounded,
                                  value: '${types.length}',
                                  label: 'Training Types',
                                  color: MobileColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: scheduleAsync.when(
                                loading: () => SkeletonCard(height: 100),
                                error: (_, __) => const SizedBox(),
                                data: (sessions) => _SummaryCard(
                                  icon: Icons.event_rounded,
                                  value: '${sessions.length}',
                                  label: 'Sessions',
                                  color: MobileColors.info,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ref.watch(membersProvider).when(
                                loading: () => SkeletonCard(height: 100),
                                error: (_, __) => const SizedBox(),
                                data: (members) => _SummaryCard(
                                  icon: Icons.people_rounded,
                                  value: '${members.length}',
                                  label: 'Active Members',
                                  color: MobileColors.success,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ref.watch(coachesProvider).when(
                                loading: () => SkeletonCard(height: 100),
                                error: (_, __) => const SizedBox(),
                                data: (coaches) => _SummaryCard(
                                  icon: Icons.sports_gymnastics_rounded,
                                  value: '${coaches.length}',
                                  label: 'Coaches',
                                  color: MobileColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Pie Chart: Training Categories ──
                        _SectionTitle(title: 'Categories Breakdown'),
                        const SizedBox(height: 12),
                        trainingTypesAsync.when(
                          loading: () => SkeletonCard(height: 200),
                          error: (e, _) => _ErrorCard(msg: l10n.error),
                          data: (types) {
                            if (types.isEmpty) return _EmptyCard(msg: 'No data');
                            final Map<String, int> catCount = {};
                            for (final t in types) {
                              final cat = t.category ?? 'Other';
                              catCount[cat] = (catCount[cat] ?? 0) + 1;
                            }
                            return _PieChartCard(catCount: catCount);
                          },
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Section Title ─────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.inter(
        color: MobileColors.darkText,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ─── Error Card ────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  final String msg;
  const _ErrorCard({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Text(
          msg,
          style: GoogleFonts.inter(color: MobileColors.danger, fontSize: 13),
        ),
      ),
    );
  }
}

// ─── Empty Card ────────────────────────────────────────────
class _EmptyCard extends StatelessWidget {
  final String msg;
  const _EmptyCard({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded, color: MobileColors.darkText3, size: 32),
            const SizedBox(height: 8),
            Text(
              msg,
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bar Chart Card ────────────────────────────────────────
class _BarChartCard extends StatelessWidget {
  final List<MapEntry<String, int>> entries;
  const _BarChartCard({required this.entries});

  static const _colors = [
    Color(0xFFD4FF00),
    Color(0xFF00E5FF),
    Color(0xFFFF6B6B),
    Color(0xFFFFD93D),
    Color(0xFF6BCB77),
    Color(0xFFC77DFF),
    Color(0xFFFF922B),
  ];

  @override
  Widget build(BuildContext context) {
    final maxY = entries.fold<int>(0, (max, e) => e.value > max ? e.value : max);
    return Container(
      height: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxY + 1).toDouble(),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${entries[groupIndex].key}\n${rod.toY.toInt()} types',
                        GoogleFonts.inter(
                          color: MobileColors.darkText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < entries.length) {
                          final name = entries[idx].key;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              name.length > 6 ? '${name.substring(0, 6)}..' : name,
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText3,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: MobileColors.darkBorder.withValues(alpha: 0.3),
                    strokeWidth: 1,
                  ),
                ),
                barGroups: entries.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final val = entry.value.value;
                  return BarChartGroupData(
                    x: idx,
                    barRods: [
                      BarChartRodData(
                        toY: val.toDouble(),
                        color: _colors[idx % _colors.length],
                        width: 20,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sessions Chart (Horizontal bar by day) ────────────────
class _SessionsChart extends StatelessWidget {
  final Map<String, int> dayCount;
  const _SessionsChart({required this.dayCount});

  static const _dayOrder = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final maxVal = dayCount.values.fold<int>(0, (m, v) => v > m ? v : m);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: _dayOrder.map((day) {
          final count = dayCount[day] ?? 0;
          final fraction = maxVal > 0 ? count / maxVal : 0.0;
          final isToday = day == _dayOrder[DateTime.now().weekday - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 32,
                  child: Text(
                    day,
                    style: GoogleFonts.inter(
                      color: isToday
                          ? MobileColors.primary
                          : MobileColors.darkText3,
                      fontSize: 12,
                      fontWeight:
                          isToday ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 24,
                        decoration: BoxDecoration(
                          color: MobileColors.darkSurface3,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: fraction,
                        child: Container(
                          height: 24,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isToday
                                  ? [
                                      MobileColors.primary,
                                      MobileColors.primary.withValues(alpha: 0.6),
                                    ]
                                  : [
                                      MobileColors.info,
                                      MobileColors.info.withValues(alpha: 0.4),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 24,
                  child: Text(
                    '$count',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Summary Card ──────────────────────────────────────────
class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedTapCard(
      onTap: () => HapticHelper.light(),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: MobileColors.darkBorder.withValues(alpha: 0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Pie Chart Card ────────────────────────────────────────
class _PieChartCard extends StatelessWidget {
  final Map<String, int> catCount;
  const _PieChartCard({required this.catCount});

  static const _colors = [
    Color(0xFFD4FF00),
    Color(0xFF00E5FF),
    Color(0xFFFF6B6B),
    Color(0xFFFFD93D),
    Color(0xFF6BCB77),
    Color(0xFFC77DFF),
    Color(0xFFFF922B),
  ];

  @override
  Widget build(BuildContext context) {
    final total = catCount.values.fold<int>(0, (s, v) => s + v);
    final entries = catCount.entries.toList();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 30,
                sections: entries.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final e = entry.value;
                  final pct = (e.value / total * 100).toStringAsFixed(0);
                  return PieChartSectionData(
                    color: _colors[idx % _colors.length],
                    value: e.value.toDouble(),
                    title: '$pct%',
                    radius: 40,
                    titleStyle: GoogleFonts.inter(
                      color: const Color(0xFF051424),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: entries.asMap().entries.map((entry) {
                final idx = entry.key;
                final e = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _colors[idx % _colors.length],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.key,
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '${e.value}',
                        style: GoogleFonts.inter(
                          color: MobileColors.darkText3,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
