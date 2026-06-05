import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class ExportBar extends StatelessWidget {
  final String title;
  final VoidCallback? onExcel;
  final VoidCallback? onPdf;
  final VoidCallback? onHtml;

  const ExportBar({super.key, required this.title, this.onExcel, this.onPdf, this.onHtml});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Icon(Icons.file_download_outlined, size: 14, color: isDark ? AppColors.darkText3 : AppColors.lightText3),
        const SizedBox(width: 6),
        Text(
          'Export',
          style: GoogleFonts.inter(
            color: isDark ? AppColors.darkText3 : AppColors.lightText3,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(width: 10),
        _ExportChip(label: 'Excel', icon: Icons.table_chart_rounded, color: AppColors.accent, onTap: onExcel ?? () {}),
        const SizedBox(width: 6),
        _ExportChip(label: 'PDF', icon: Icons.picture_as_pdf_rounded, color: AppColors.warm, onTap: onPdf ?? () {}),
        const SizedBox(width: 6),
        _ExportChip(label: 'HTML', icon: Icons.code_rounded, color: AppColors.blue, onTap: onHtml ?? () {}),
      ],
    );
  }
}

class _ExportChip extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ExportChip({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  State<_ExportChip> createState() => _ExportChipState();
}

class _ExportChipState extends State<_ExportChip> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _hovering ? widget.color.withValues(alpha: 0.1) : (isDark ? AppColors.darkSurface2 : AppColors.lightSurface2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovering ? widget.color.withValues(alpha: 0.3) : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 12, color: _hovering ? widget.color : (isDark ? AppColors.darkText3 : AppColors.lightText3)),
              const SizedBox(width: 5),
              Text(
                widget.label,
                style: GoogleFonts.inter(
                  color: _hovering ? widget.color : (isDark ? AppColors.darkText2 : AppColors.lightText2),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
