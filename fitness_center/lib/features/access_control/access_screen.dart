import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';

class AccessScreen extends ConsumerWidget {
  const AccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rolesAsync = ref.watch(rolesProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;
    final surface2 = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;

    final roleColors = {
      'super_admin': AppColors.accent,
      'admin': AppColors.blue,
      'operator': AppColors.warm,
      'branch_manager': AppColors.purple,
      'coach': AppColors.accent2,
      'front_desk': AppColors.red,
      'staff': AppColors.darkText3,
    };

    final roleIcons = {
      'super_admin': Icons.shield_rounded,
      'admin': Icons.admin_panel_settings_rounded,
      'operator': Icons.manage_accounts_rounded,
      'branch_manager': Icons.store_rounded,
      'coach': Icons.fitness_center_rounded,
      'front_desk': Icons.desk_rounded,
      'staff': Icons.person_rounded,
    };

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Access Control', icon: Icons.lock_rounded),
            const SizedBox(height: 24),
            rolesAsync.when(
              data: (List<Map<String, dynamic>> roles) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: KpiCard(title: 'Roles', value: '${roles.length}', subtitle: 'defined', color: AppColors.accent, icon: Icons.admin_panel_settings_rounded, gradient: AppColors.accentGradient)),
                      const SizedBox(width: 12),
                      Expanded(child: KpiCard(title: 'Staff', value: '${roles.length}', subtitle: 'active', color: AppColors.blue, icon: Icons.groups_rounded, gradient: AppColors.blueGradient)),
                      const SizedBox(width: 12),
                      Expanded(child: KpiCard(title: 'Branches', value: '${branches.length}', subtitle: 'locations', color: AppColors.warm, icon: Icons.location_on_rounded, gradient: AppColors.warmGradient)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SectionHeader(title: 'Role Definitions', icon: Icons.vpn_key_rounded),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 14, runSpacing: 14,
                    children: roles.map((role) {
                      final clr = roleColors[role['name']] ?? AppColors.darkText3;
                      final icon = roleIcons[role['name']] ?? Icons.key_rounded;
                      List<String> permissions = [];
                      try {
                        final p = role['permissions'];
                        if (p != null) {
                          final parsed = jsonDecode(p.toString());
                          if (parsed is List) permissions = parsed.map((e) => e.toString()).toList();
                        }
                      } catch (_) {}
                      return Container(
                        width: 280,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: clr.withValues(alpha: 0.3), width: 1),
                          boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [clr, clr.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(role['name'].toString().replaceAll('_', ' ').toUpperCase(), style: GoogleFonts.inter(color: clr, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.3))),
                          ]),
                          const SizedBox(height: 12),
                          if (role['description'] != null && role['description'].toString().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(role['description'], style: GoogleFonts.inter(color: textColor3, fontSize: 11)),
                            ),
                          if (permissions.isNotEmpty) ...[
                            Text('PERMISSIONS', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: textColor3)),
                            const SizedBox(height: 6),
                            ...permissions.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(children: [
                                Icon(Icons.check_circle_rounded, size: 12, color: clr),
                                const SizedBox(width: 6),
                                Expanded(child: Text(p, style: GoogleFonts.inter(color: textColor3, fontSize: 10, fontWeight: FontWeight.w500))),
                              ]),
                            )),
                          ],
                        ]),
                      );
                    }).toList(),
                  ),
                ],
              ),
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())),
              error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(40), child: Text('Error: $e'))),
            ),
          ],
        ),
      ),
    );
  }
}
