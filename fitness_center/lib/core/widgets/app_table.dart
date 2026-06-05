import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class AppTable extends StatelessWidget {
  final List<(String, String, double)> columns;
  final List<List<dynamic>> rows;
  final int maxRows;
  final ValueChanged<int>? onRowTap;
  final int selectedRow;

  const AppTable({
    super.key,
    required this.columns,
    required this.rows,
    this.maxRows = 20,
    this.onRowTap,
    this.selectedRow = -1,
  });

  @override
  Widget build(BuildContext context) {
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
          constraints: BoxConstraints(minWidth: columns.fold<double>(0, (s, c) => s + c.$3)),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
            ),
            dataRowColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.hovered)) {
                return (isDark ? AppColors.darkSurface2 : AppColors.lightSurface2).withValues(alpha: 0.5);
              }
              return null;
            }),
            columns: columns.map((col) => DataColumn(
              label: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  col.$2.toUpperCase(),
                  style: GoogleFonts.inter(
                    color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            )).toList(),
            rows: List.generate(displayRows.length, (i) {
              final row = displayRows[i];
              final isSelected = i == selectedRow;
              return DataRow(
                selected: isSelected,
                onSelectChanged: onRowTap != null ? (_) => onRowTap!(i) : null,
                cells: row.map((cell) => DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Text(
                      cell?.toString() ?? '',
                      style: GoogleFonts.inter(
                        color: isSelected
                            ? (isDark ? AppColors.darkText : AppColors.lightText)
                            : (isDark ? AppColors.darkText2 : AppColors.lightText2),
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                )).toList(),
              );
            }),
          ),
        ),
      ),
    );
  }
}
