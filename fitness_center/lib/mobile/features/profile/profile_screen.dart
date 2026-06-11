// ═══════════════════════════════════════════════════════════════
// Profile Screen
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';
import '../../../core/providers.dart';
import '../attendance/attendance_screen.dart';
import '../subscription/help_requests_screen.dart';
import '../subscription/trainer_subscribers_screen.dart';
import '../mobile_shell.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(gradient: MobileColors.headerGradient),
              child: Column(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        user.initials,
                        style: GoogleFonts.inter(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user.fullName,
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(user.email,
                      style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(user.isTrainer ? Icons.school_rounded : Icons.person_rounded, color: MobileColors.primary, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          user.isTrainer ? 'مدرب' : 'متدرب',
                          style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Account
                _sectionTitle(context, 'الحساب'),
                _item(
                  context, Icons.person_outline_rounded, 'تعديل المعلومات', 'الاسم، الهاتف، السيرة الذاتية',
                  () => _showEditProfile(context, ref),
                ),
                _item(
                  context, Icons.lock_outline_rounded, 'كلمة المرور', 'تغيير كلمة المرور',
                  () => _showChangePassword(context, ref),
                ),
                const SizedBox(height: 16),

                // Activity
                _sectionTitle(context, 'النشاط'),
                _item(
                  context, Icons.event_available_rounded, 'الحضور', 'سجل الحضور والانصراف',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceScreen())),
                ),
                if (user.isTrainer) ...[
                  _item(
                    context, Icons.people_rounded, 'مشتركي', 'إدارة المتدربين',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => TrainerSubscribersScreen(trainerId: user.id))),
                  ),
                  _item(
                    context, Icons.support_agent_rounded, 'طلبات المساعدة', 'استقبال طلبات يوم واحد',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpRequestsScreen())),
                  ),
                ] else ...[
                  _item(
                    context, Icons.support_agent_rounded, 'طلبات المساعدة', 'طلبات مدرب ليوم واحد',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpRequestsScreen())),
                  ),
                ],
                _item(
                  context, Icons.notifications_outlined, 'الإشعارات', 'كل إشعاراتك',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                ),
                const SizedBox(height: 16),

                // Preferences
                _sectionTitle(context, 'التفضيلات'),
                _themeToggle(ref, isDark),
                const SizedBox(height: 16),

                // About
                _sectionTitle(context, 'عن التطبيق'),
                _item(
                  context, Icons.info_outline_rounded, 'الإصدار', '1.0.0',
                  null,
                ),
                const SizedBox(height: 16),

                // Logout
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context, ref),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MobileColors.danger,
                      side: const BorderSide(color: MobileColors.danger),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('تسجيل الخروج'),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(text,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).brightness == Brightness.dark
                ? MobileColors.darkText3
                : MobileColors.lightText3,
          )),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, String? subtitle, VoidCallback? onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? MobileColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
          ),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: MobileColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: MobileColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                    if (subtitle != null)
                      Text(subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                          )),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.chevron_left_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeToggle(WidgetRef ref, bool isDark) {
    final isDarkTheme = ref.watch(mobileDarkProvider);
    return GestureDetector(
      onTap: () => ref.read(mobileDarkProvider.notifier).toggle(),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? MobileColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: MobileColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isDarkTheme ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: MobileColors.primary,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isDarkTheme ? 'الوضع الداكن' : 'الوضع الفاتح',
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                  Text('تبديل مظهر التطبيق',
                      style: GoogleFonts.inter(fontSize: 12, color: isDark ? MobileColors.darkText3 : MobileColors.lightText3)),
                ],
              ),
            ),
            Switch(value: isDarkTheme, onChanged: (_) => ref.read(mobileDarkProvider.notifier).toggle()),
          ],
        ),
      ),
    );
  }

  void _showEditProfile(BuildContext context, WidgetRef ref) {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('تعديل المعلومات',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم الكامل')),
            const SizedBox(height: 12),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await ref.read(mobileAuthProvider.notifier).updateProfile({
                  'full_name': nameCtrl.text.trim(),
                  'phone': phoneCtrl.text.trim(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePassword(BuildContext context, WidgetRef ref) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تغيير كلمة المرور'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: currentCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور الحالية')),
            const SizedBox(height: 8),
            TextField(controller: newCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              // use the global auth service for change password
              final ok = await ref.read(authActionsProvider).changePassword(currentCtrl.text, newCtrl.text);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ok ? 'تم التغيير' : 'فشل التغيير')),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من التطبيق؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              await ref.read(mobileAuthProvider.notifier).logout();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: MobileColors.danger),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
  }
}
