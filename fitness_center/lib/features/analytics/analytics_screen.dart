import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/providers.dart';
import '../../core/config/constants.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/section_header.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  String _selectedBranch = 'All Branches';

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Analytics',
              icon: Icons.analytics_rounded,
              trailing: _buildBranchFilter(isDark),
            ),
            const SizedBox(height: 20),
            ref.watch(analyticsStatsProvider).when(
              data: (stats) {
                final totalMembers = stats['totalMembers'] as int;
                final activeMembers = stats['activeMembers'] as int;
                final totalRevenue = stats['totalRevenue'] as double;
                final totalPurchases = stats['totalPurchases'] as int;
                final totalCoaches = stats['totalCoaches'] as int;
                final avgRating = stats['avgRating'] as double;
                final premium = stats['premium'] as int;
                final standard = stats['standard'] as int;
                final casual = stats['casual'] as int;
                final branchCounts = stats['branchCounts'] as Map<String, int>;
                final catCounts = stats['catCounts'] as Map<String, int>;

                final avgSpend = totalMembers > 0 ? totalRevenue / totalMembers : 0.0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: KpiCard(title: 'Members', value: '$totalMembers', subtitle: '$activeMembers active', color: AppColors.accent, icon: Icons.people_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Revenue', value: 'G\$${_fmtRevenue(totalRevenue)}', subtitle: '${_selectedBranch == 'All Branches' ? 'all branches' : _selectedBranch}', color: AppColors.blue, icon: Icons.attach_money_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Transactions', value: '$totalPurchases', subtitle: 'all time', color: AppColors.purple, icon: Icons.receipt_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Avg Spend', value: 'G\$${avgSpend.toStringAsFixed(0)}', subtitle: 'per member', color: AppColors.warm, icon: Icons.trending_up_rounded)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: KpiCard(title: 'Coaches', value: '$totalCoaches', subtitle: 'staff', color: AppColors.accent2, icon: Icons.school_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Avg Rating', value: '${avgRating.toStringAsFixed(1)}/5', subtitle: 'coach rating', color: AppColors.blue, icon: Icons.star_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Premium', value: '$premium', subtitle: 'members', color: AppColors.purple, icon: Icons.diamond_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Standard', value: '$standard', subtitle: 'members', color: AppColors.warm, icon: Icons.card_membership_rounded)),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionHeader(title: 'Member Segments', icon: Icons.pie_chart_rounded),
                              const SizedBox(height: 16),
                              _buildSegmentChart(isDark, premium, standard, casual, totalMembers),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionHeader(title: 'Branch Distribution', icon: Icons.location_city_rounded),
                              const SizedBox(height: 16),
                              _buildBranchChart(isDark, branchCounts, totalMembers),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    if (catCounts.isNotEmpty) ...[
                      SectionHeader(title: 'Training Categories', icon: Icons.fitness_center_rounded),
                      const SizedBox(height: 16),
                      _buildCategoryBars(isDark, catCounts),
                    ],
                    const SizedBox(height: 28),
                    SectionHeader(title: 'Member Summary', icon: Icons.table_chart_rounded),
                    const SizedBox(height: 16),
                    AppTable(
                      columns: const [
                        ('sg', 'Segment', 200),
                        ('m', 'Members', 80),
                        ('pct', 'Share', 80),
                      ],
                      rows: [
                        ['Premium', '$premium', '${totalMembers > 0 ? (premium * 100 / totalMembers).toStringAsFixed(1) : '0'}%'],
                        ['Standard', '$standard', '${totalMembers > 0 ? (standard * 100 / totalMembers).toStringAsFixed(1) : '0'}%'],
                        ['Casual', '$casual', '${totalMembers > 0 ? (casual * 100 / totalMembers).toStringAsFixed(1) : '0'}%'],
                        ['Active', '$activeMembers', '${totalMembers > 0 ? (activeMembers * 100 / totalMembers).toStringAsFixed(1) : '0'}%'],
                        ['Inactive', '${totalMembers - activeMembers}', '${totalMembers > 0 ? ((totalMembers - activeMembers) * 100 / totalMembers).toStringAsFixed(1) : '0'}%'],
                      ],
                    ),
                  ],
                );
              },
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())),
              error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(40), child: Text('Error: $e'))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchFilter(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: DropdownButton<String>(
        value: _selectedBranch,
        underline: const SizedBox(),
        isDense: true,
        style: GoogleFonts.inter(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 11),
        items: ['All Branches', ...branches].map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
        onChanged: (v) => setState(() => _selectedBranch = v ?? 'All Branches'),
      ),
    );
  }

  Widget _buildSegmentChart(bool isDark, int premium, int standard, int casual, int total) {
    if (total == 0) return const Center(child: Text('No data', style: TextStyle(fontSize: 12, color: Colors.grey)));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.5),
      ),
      child: Column(children: [
        SizedBox(
          height: 180,
          child: PieChart(PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 40,
            sections: [
              PieChartSectionData(value: premium.toDouble(), color: AppColors.accent, title: '$premium', titleStyle: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700), radius: 55),
              PieChartSectionData(value: standard.toDouble(), color: AppColors.blue, title: '$standard', titleStyle: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700), radius: 55),
              PieChartSectionData(value: casual.toDouble(), color: AppColors.purple, title: '$casual', titleStyle: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700), radius: 55),
            ],
          )),
        ),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _legendDot(AppColors.accent, 'Premium ($premium)'),
          const SizedBox(width: 16),
          _legendDot(AppColors.blue, 'Standard ($standard)'),
          const SizedBox(width: 16),
          _legendDot(AppColors.purple, 'Casual ($casual)'),
        ]),
      ]),
    );
  }

  Widget _buildBranchChart(bool isDark, Map<String, int> branchCounts, int total) {
    if (total == 0) return const Center(child: Text('No data', style: TextStyle(fontSize: 12, color: Colors.grey)));
    final entries = branchCounts.entries.toList();
    final colors = [AppColors.accent, AppColors.blue, AppColors.purple, AppColors.warm];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.5),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: BarChart(BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: entries.isEmpty ? 10.0 : (entries.map((e) => e.value.toDouble()).reduce((a, b) => a > b ? a : b) * 1.2),
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: false),
              barGroups: List.generate(entries.length, (i) {
                return BarChartGroupData(x: i, barRods: [
                  BarChartRodData(toY: entries[i].value.toDouble(), color: colors[i % colors.length], width: 30, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
                ]);
              }),
            )),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: List.generate(entries.length, (i) {
              return _legendDot(colors[i % colors.length], '${entries[i].key} (${entries[i].value})');
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBars(bool isDark, Map<String, int> catCounts) {
    final sorted = catCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.isEmpty ? 1 : sorted.first.value;
    final barColor = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.5),
      ),
      child: Column(
        children: sorted.map((entry) {
          final pct = maxVal > 0 ? entry.value / maxVal : 0.0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              SizedBox(width: 120, child: Text(entry.key, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: isDark ? AppColors.darkText2 : AppColors.lightText2))),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: barColor, valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent)),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(width: 30, child: Text('${entry.value}', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent), textAlign: TextAlign.right)),
            ]),
          );
        }).toList(),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 4),
      Text(label, style: GoogleFonts.inter(fontSize: 10, color: AppColors.darkText3)),
    ]);
  }

  String _fmtRevenue(double n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }
}
