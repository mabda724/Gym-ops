// ═══════════════════════════════════════════════════════════════
// Attendance Screen - history + check-in
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/mobile_theme.dart';
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: MobileAppBar(title: 'الحضور', showGradient: true, onBack: () => Navigator.pop(context)),
      body: Column(
        children: [
          // Big check-in card
          Container(
            margin: const EdgeInsets.all(16),
            child: _checkInCard(context, ref, user.id, user.branch),
          ),
          // History
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final historyAsync = ref.watch(attendanceHistoryProvider(user.id));
                return historyAsync.when(
                  data: (list) {
                    if (list.isEmpty) {
                      return const MobileEmptyState(icon: Icons.event_busy_rounded, title: 'لا يوجد سجل حضور');
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _attendanceItem(context, list[i], isDark),
                    );
                  },
                  loading: () => const MobileLoading(),
                  error: (e, _) => MobileErrorView(message: e.toString()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkInCard(BuildContext context, WidgetRef ref, String userId, String? branch) {
    final activeAsync = ref.watch(activeCheckInProvider(userId));
    return activeAsync.when(
      data: (active) {
        if (active != null) {
          final since = DateTime.now().difference(active.checkIn);
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF059669)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.check_circle_rounded, color: MobileColors.success, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('أنت في النادي',
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                          Text('منذ ${_formatDuration(since)}',
                              style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(mobileServiceProvider).checkOut(active.id);
                      ref.read(attendanceRefreshProvider.notifier).state++;
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم تسجيل الخروج')),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('تسجيل الخروج'),
                  ),
                ),
              ],
            ),
          );
        }
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.login_rounded, color: MobileColors.info, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('سجّل دخولك',
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                        Text('لتسجيل حضورك اليوم',
                            style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await ref.read(mobileServiceProvider).checkIn(userId, branch: branch);
                    ref.read(attendanceRefreshProvider.notifier).state++;
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تسجيل الدخول')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: MobileColors.info,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.fingerprint_rounded, size: 18),
                  label: const Text('دخول'),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const MobileLoading(),
      error: (e, _) => Text('خطأ: $e'),
    );
  }

  Widget _attendanceItem(BuildContext context, AttendanceLog log, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? MobileColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: MobileColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.event_available_rounded, color: MobileColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('EEEE, d MMM yyyy', 'ar').format(log.checkIn),
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('دخول: ${DateFormat('HH:mm').format(log.checkIn)} • ${log.checkOut != null ? "خروج: ${DateFormat('HH:mm').format(log.checkOut!)}" : "نشط"}',
                    style: GoogleFonts.inter(fontSize: 12, color: isDark ? MobileColors.darkText3 : MobileColors.lightText3)),
              ],
            ),
          ),
          if (log.duration != null)
            Text(_formatDuration(log.duration!),
                style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    if (d.inHours > 0) return '${d.inHours}س ${d.inMinutes % 60}د';
    return '${d.inMinutes}د';
  }
}
