import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';

class AccessScreen extends ConsumerWidget {
  const AccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final rolesAsync = ref.watch(rolesProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;
    final surface2 = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    
    // RBAC: Check if user can manage permissions
    bool canManagePermissions = currentUser?.role == 'super_admin' || currentUser?.role == 'developer' || 
        (currentUser?.role == 'admin' && currentUser?.canManagePermissions == true);
    bool canViewAccessControl = currentUser?.role == 'super_admin' || currentUser?.role == 'developer' || currentUser?.role == 'admin';
    
    if (!canViewAccessControl) {
      return Container(
        color: bgColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_rounded, size: 64, color: AppColors.accent),
              const SizedBox(height: 16),
              Text(
                'Access Denied',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You do not have permission to access access control',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: isDark ? AppColors.darkText3 : AppColors.lightText3,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final roleColors = {
      'developer': AppColors.accent,
      'super_admin': AppColors.blue,
      'admin': AppColors.purple,
      'receptionist': AppColors.warm,
      'trainer': AppColors.accent2,
      'client': AppColors.darkText3,
    };

    final roleIcons = {
      'developer': Icons.code_rounded,
      'super_admin': Icons.shield_rounded,
      'admin': Icons.admin_panel_settings_rounded,
      'receptionist': Icons.desk_rounded,
      'trainer': Icons.fitness_center_rounded,
      'client': Icons.person_rounded,
    };

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.accessControl,
      autoStart: true,
      child: Container(
        color: bgColor,
        child: SingleChildScrollView(
        padding: EdgeInsets.all(ResponsiveBuilder.isMobile(context) ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Access Control',
              icon: Icons.lock_rounded,
              trailing: canManagePermissions ? Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(children: [
                      Icon(Icons.admin_panel_settings_rounded, size: 14, color: AppColors.accent),
                      const SizedBox(width: 6),
                      Text('Can Manage Permissions', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ],
              ) : null,
            ),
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
                  SectionHeader(title: 'Role Definitions', icon: Icons.vpn_key_rounded, trailing: OnboardingHelpButton(tutorial: OnboardingTutorial.accessControl)),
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
              loading: () => const ScreenSkeleton(kpiCount: 2, showTable: false),
              error: (e, _) => StateWidget(
                type: StateType.error,
                message: 'Failed to load access control data',
                onRetry: () { refreshUsers(ref); refreshRoles(ref); },
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
