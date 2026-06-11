import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import 'responsive_builder.dart';

class ResponsiveTable extends StatelessWidget {
  final List<(String, String, double)> columns;
  final List<List<dynamic>> rows;
  final int maxRows;
  final ValueChanged<int>? onRowTap;
  final int selectedRow;
  final double mobileBreakpoint;

  const ResponsiveTable({
    super.key,
    required this.columns,
    required this.rows,
    this.maxRows = 20,
    this.onRowTap,
    this.selectedRow = -1,
    this.mobileBreakpoint = 600,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileBreakpoint: mobileBreakpoint,
      mobile: _buildCardList(context),
      tablet: _buildDataTable(context),
      desktop: _buildDataTable(context),
    );
  }

  Widget _buildCardList(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayRows = rows.take(maxRows).toList();

    if (displayRows.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: _cardDecoration(isDark),
        child: Center(
          child: Text('No data available',
              style: GoogleFonts.inter(
                  color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                  fontSize: 13)),
        ),
      );
    }

    return Column(
      children: List.generate(displayRows.length, (i) {
        final row = displayRows[i];
        final isSelected = i == selectedRow;
        return GestureDetector(
          onTap: onRowTap != null ? () => onRowTap!(i) : null,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: _cardDecoration(isDark, isSelected: isSelected),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildCardFields(row, columns, isDark, isSelected),
            ),
          ),
        );
      }),
    );
  }

  List<Widget> _buildCardFields(
      List<dynamic> row, List<(String, String, double)> cols, bool isDark, bool isSelected) {
    final List<Widget> fields = [];
    final int limit = cols.length > 4 ? 4 : cols.length;

    for (int i = 0; i < limit && i < row.length; i++) {
      final col = cols[i];
      fields.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(
                  col.$2.toUpperCase(),
                  style: GoogleFonts.inter(
                    color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  row[i]?.toString() ?? '',
                  style: GoogleFonts.inter(
                    color: isSelected
                        ? (isDark ? AppColors.darkText : AppColors.lightText)
                        : (isDark ? AppColors.darkText2 : AppColors.lightText2),
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (cols.length > 4) {
      fields.add(
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '+${cols.length - 4} more fields',
            style: GoogleFonts.inter(
              color: AppColors.accent,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return fields;
  }

  BoxDecoration _cardDecoration(bool isDark, {bool isSelected = false}) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isSelected
            ? AppColors.accent.withValues(alpha: 0.4)
            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        width: isSelected ? 1.5 : 0.5,
      ),
      boxShadow: isSelected ? AppColors.glowShadow(AppColors.accent) : null,
    );
  }

  Widget _buildDataTable(BuildContext context) {
    final displayRows = rows.take(maxRows).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
        boxShadow: isDark ? null : AppColors.lightShadowSm,
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minWidth: columns.fold<double>(0, (s, c) => s + c.$3)),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
            ),
            dataRowColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.hovered)) {
                return (isDark ? AppColors.darkSurface2 : AppColors.lightSurface2)
                    .withValues(alpha: 0.5);
              }
              return null;
            }),
            columns: columns
                .map((col) => DataColumn(
                      label: Container(
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Text(
                          col.$2.toUpperCase(),
                          style: GoogleFonts.inter(
                            color: isDark
                                ? AppColors.darkText3
                                : AppColors.lightText3,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ))
                .toList(),
            rows: List.generate(displayRows.length, (i) {
              final row = displayRows[i];
              final isSelected = i == selectedRow;
              return DataRow(
                selected: isSelected,
                onSelectChanged:
                    onRowTap != null ? (_) => onRowTap!(i) : null,
                cells: row
                    .map((cell) => DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xs),
                            child: Text(
                              cell?.toString() ?? '',
                              style: GoogleFonts.inter(
                                color: isSelected
                                    ? (isDark
                                        ? AppColors.darkText
                                        : AppColors.lightText)
                                    : (isDark
                                        ? AppColors.darkText2
                                        : AppColors.lightText2),
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              );
            }),
          ),
        ),
      ),
    );
  }
}
