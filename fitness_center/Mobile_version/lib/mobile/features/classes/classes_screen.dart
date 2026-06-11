// ═══════════════════════════════════════════════════════════════
// Classes Screen — Schedule + Booking
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class ClassesScreen extends ConsumerWidget {
  const ClassesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sessionsAsync = ref.watch(scheduleSessionsProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Text(l10n.classes, style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 22, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: sessionsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: MobileColors.primary)),
                error: (e, _) => Center(child: Text('Error', style: GoogleFonts.inter(color: MobileColors.danger))),
                data: (sessions) {
                  if (sessions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_busy_rounded, color: MobileColors.darkText3, size: 48),
                          const SizedBox(height: 16),
                          Text(l10n.noData, style: GoogleFonts.inter(color: MobileColors.darkText3)),
                        ],
                      ),
                    );
                  }
                  // Group by day
                  final grouped = <String, List<MobileScheduleSession>>{};
                  for (final s in sessions) {
                    final day = s.dayOfWeek ?? 'Other';
                    grouped.putIfAbsent(day, () => []).add(s);
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: grouped.length,
                    itemBuilder: (ctx, i) {
                      final day = grouped.keys.elementAt(i);
                      final daySessions = grouped[day]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(day, style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          ...daySessions.map((s) => _SessionCard(session: s, l10n: l10n)),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionCard extends ConsumerWidget {
  final MobileScheduleSession session;
  final AppLocalizations l10n;
  const _SessionCard({required this.session, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final spotsLeft = (session.capacity ?? 0) - (session.enrolled ?? 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: MobileColors.darkSurface2, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: MobileColors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(session.startTime?.split(':').first ?? '--', style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 16, fontWeight: FontWeight.w700)),
                Text(session.startTime?.split(':').last ?? '', style: GoogleFonts.inter(color: MobileColors.primary, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.className ?? '', style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600)),
                Text('${session.coachName ?? ""} · ${session.durationMinutes ?? 0} ${l10n.min}', style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$spotsLeft spots', style: GoogleFonts.inter(color: spotsLeft > 5 ? MobileColors.success : MobileColors.warning, fontSize: 11)),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: spotsLeft > 0 ? () async {
                  final svc = ref.read(mobileServiceProvider);
                  if (user != null) {
                    await svc.bookClass(memberId: user.id, sessionId: session.id);
                    ref.invalidate(scheduleSessionsProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${l10n.confirm}: ${session.className}'), backgroundColor: MobileColors.success),
                      );
                    }
                  }
                } : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: spotsLeft > 0 ? MobileColors.primary : MobileColors.darkSurface3,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    spotsLeft > 0 ? l10n.confirm : 'Full',
                    style: GoogleFonts.inter(
                      color: spotsLeft > 0 ? const Color(0xFF051424) : MobileColors.darkText3,
                      fontSize: 12, fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
