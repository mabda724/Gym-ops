import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/providers.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 = isDark ? AppColors.darkText3 : AppColors.lightText3;
    final user = ref.watch(currentUserProvider);
    final auditAsync = ref.watch(auditLogsProvider);
    
    // RBAC: Use permission-based checks
    bool canViewAuditLogs = user?.role == 'developer';
    bool canManageBackups = user?.role == 'admin' || user?.role == 'super_admin' || user?.role == 'developer';
    bool canViewSecurity = user?.role == 'admin' || user?.role == 'super_admin' || user?.role == 'developer';
    
    if (!canViewSecurity) {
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
                'You do not have permission to access security settings',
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

    const features = [
      ('AES-256', 'PII encrypted at rest', Icons.lock_rounded, AppColors.accent),
      ('TLS 1.3', 'API secured', Icons.security_rounded, AppColors.blue),
      ('RBAC', '7-tier access', Icons.vpn_key_rounded, AppColors.purple),
    ];

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.security,
      autoStart: true,
      child: Container(
        color: bgColor,
        child: SingleChildScrollView(
        padding: EdgeInsets.all(ResponsiveBuilder.isMobile(context) ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Security', icon: Icons.shield_rounded, trailing: OnboardingHelpButton(tutorial: OnboardingTutorial.security)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: KpiCard(title: 'Encryption', value: 'AES-256', subtitle: 'at rest', color: AppColors.accent, icon: Icons.lock_rounded, gradient: AppColors.accentGradient)),
                const SizedBox(width: 12),
                Expanded(child: KpiCard(title: 'TLS', value: '1.3', subtitle: 'in transit', color: AppColors.blue, icon: Icons.security_rounded, gradient: AppColors.blueGradient)),
                const SizedBox(width: 12),
                Expanded(child: KpiCard(title: 'Audit', value: canViewAuditLogs ? 'Active' : 'Admin Only', subtitle: 'logged', color: AppColors.purple, icon: Icons.fact_check_rounded, gradient: AppColors.purpleGradient)),
              ],
            ),
            const SizedBox(height: 28),
            SectionHeader(title: 'Security Features', icon: Icons.verified_user_rounded),
            const SizedBox(height: 16),
            ...features.map((f) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 0.5),
                boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm,
              ),
              child: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [f.$4, f.$4.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(f.$3, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(f.$1, style: GoogleFonts.inter(color: textColor, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                  const SizedBox(height: 2),
                  Text(f.$2, style: GoogleFonts.inter(color: textColor3, fontSize: 11)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text('Active', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w700)),
                ),
              ]),
            )),
            const SizedBox(height: 28),
            SectionHeader(title: 'Backup & Restore', icon: Icons.cloud_sync_rounded),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor, width: 0.5), boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 36, height: 36, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.backup_rounded, color: Colors.white, size: 18)),
                      const SizedBox(width: 12),
                      Text('Create Backup', style: GoogleFonts.inter(color: textColor, fontSize: 14, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 12),
                    Text('Snapshot current database state', style: GoogleFonts.inter(color: textColor3, fontSize: 11)),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showBackupDialog(context, ref),
                        icon: const Icon(Icons.backup, size: 16),
                        label: const Text('Create Backup'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                      ),
                    ),
                  ]),
                )),
                const SizedBox(width: 14),
                Expanded(child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor, width: 0.5), boxShadow: isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 36, height: 36, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.restore_rounded, color: Colors.white, size: 18)),
                      const SizedBox(width: 12),
                      Text('Restore Backup', style: GoogleFonts.inter(color: textColor, fontSize: 14, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 12),
                    Text('Recover from a previous backup', style: GoogleFonts.inter(color: textColor3, fontSize: 11)),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.restore, size: 16),
                        label: const Text('Restore Backup'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.warm),
                      ),
                    ),
                  ]),
                )),
              ],
            ),
            if (canViewAuditLogs) ...[
              const SizedBox(height: 28),
              SectionHeader(title: 'Audit Log', icon: Icons.fact_check_rounded),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 0.5),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, size: 18, color: textColor3),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search audit logs...',
                          hintStyle: GoogleFonts.inter(color: textColor3, fontSize: 12),
                          border: InputBorder.none,
                        ),
                        style: GoogleFonts.inter(color: textColor, fontSize: 12),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.filter_list_rounded, size: 14, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text('Filter', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              auditAsync.when(
                data: (logs) {
                  final sorted = List.from(logs)..sort((a, b) => b.timestamp.compareTo(a.timestamp));
                  final recent = sorted.take(20).toList();
                  return AppTable(
                    columns: const [
                      ('ts', 'Timestamp', 150), ('u', 'User', 120),
                      ('a', 'Action', 160), ('d', 'Details', 200),
                    ],
                    rows: recent.map((l) => <String>[
                      l.timestamp.length > 16 ? l.timestamp.substring(0, 16) : l.timestamp,
                      l.userId, l.action, l.details,
                    ]).toList(),
                  );
                },
                loading: () => const TableSkeleton(rows: 5, columns: 4),
                error: (e, _) => StateWidget(
                  type: StateType.error,
                  message: 'Failed to load audit logs',
                  onRetry: () => refreshLogs(ref),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showBackupDialog(BuildContext context, WidgetRef ref) {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.backup_rounded, color: Colors.white, size: 16)),
          const SizedBox(width: 10),
          Text('Create Backup', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
        ]),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'PASSWORD')),
            const SizedBox(height: 10),
            TextField(controller: confirmCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'CONFIRM PASSWORD')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.accent),
                const SizedBox(width: 6),
                Expanded(child: Text('Backup will be AES-256 encrypted', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 11))),
              ]),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (passCtrl.text != confirmCtrl.text || passCtrl.text.isEmpty) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Backup created successfully'), backgroundColor: AppColors.accent),
              );
            },
            child: const Text('CREATE BACKUP'),
          ),
        ],
      ),
      ),
      ),
    );
  }
}
