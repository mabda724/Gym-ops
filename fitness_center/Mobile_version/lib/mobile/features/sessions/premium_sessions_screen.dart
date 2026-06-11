import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/widgets/async_state_widgets.dart';
import '../../core/widgets/mobile_ui_utils.dart' hide GlassCard;
import '../../models/mobile_models.dart';
import '../../providers/mobile_providers.dart';
import '../home/premium_dashboard_theme.dart';
import '../home/premium_glass_widgets.dart';

class PremiumSessionsScreen extends ConsumerWidget {
  const PremiumSessionsScreen({super.key});

  String _formatSessionTime(MobileScheduleSession session) {
    final day = session.dayOfWeek ?? session.sessionDate ?? 'TBD';
    final time = session.startTime ?? '';
    return time.isEmpty ? day : '$day · $time';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    final scheduleAsync = ref.watch(scheduleSessionsProvider);
    final traineeSessionsAsync = user == null
        ? const AsyncValue<List<dynamic>>.data([])
        : ref.watch(traineeSessionsProvider(user.customerId));

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          HapticHelper.light();
          ref.invalidate(scheduleSessionsProvider);
          if (user != null) {
            ref.invalidate(traineeSessionsProvider(user.customerId));
          }
          await Future<void>.delayed(const Duration(milliseconds: 400));
        },
        color: PremiumDashboardColors.purplePrimary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text('Sessions', style: PremiumDashboardTextStyles.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Your upcoming scheduled sessions',
                style: PremiumDashboardTextStyles.subtitleMedium,
              ),
              const SizedBox(height: 32),
              traineeSessionsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
                error: (_, __) => const SizedBox.shrink(),
                data: (sessions) {
                  if (sessions.isEmpty) return const SizedBox.shrink();
                  final upcoming = sessions.first as Map<String, dynamic>;
                  final coach = upcoming['coaches'] as Map<String, dynamic>?;
                  final coachName = coach != null
                      ? '${coach['first_name'] ?? ''} ${coach['last_name'] ?? ''}'
                          .trim()
                      : 'Your trainer';

                  return GlassCard(
                    borderRadius: 28,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: PremiumDashboardColors.purpleNeonGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'UPCOMING',
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Personal Training',
                          style: PremiumDashboardTextStyles.cardTitle.copyWith(
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              color: PremiumDashboardColors.purplePrimary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${upcoming['session_date'] ?? 'TBD'} ${upcoming['session_time'] ?? ''}'
                                  .trim(),
                              style: PremiumDashboardTextStyles.cardSubtitle,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_rounded,
                              color: PremiumDashboardColors.tealPrimary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'with $coachName',
                              style: PremiumDashboardTextStyles.cardSubtitle,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Class Schedule',
                style: PremiumDashboardTextStyles.cardTitle.copyWith(
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 16),
              AsyncStateView<List<MobileScheduleSession>>(
                value: scheduleAsync,
                onRetry: () => ref.invalidate(scheduleSessionsProvider),
                emptyTitle: 'No sessions scheduled',
                emptyMessage: 'New classes will appear here when available.',
                builder: (sessions) => Column(
                  children: sessions.take(8).map((session) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    PremiumDashboardColors.purplePrimary
                                        .withValues(alpha: 0.8),
                                    PremiumDashboardColors.purpleSecondary
                                        .withValues(alpha: 0.4),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.calendar_today_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.className ?? 'Group Class',
                                    style: PremiumDashboardTextStyles.cardTitle
                                        .copyWith(fontSize: 16),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatSessionTime(session),
                                    style:
                                        PremiumDashboardTextStyles.cardSubtitle,
                                  ),
                                  if (session.coachName != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      session.coachName!,
                                      style: PremiumDashboardTextStyles
                                          .cardSubtitle
                                          .copyWith(
                                        color: PremiumDashboardColors.tealPrimary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (session.durationMinutes != null)
                              Text(
                                '${session.durationMinutes}m',
                                style: PremiumDashboardTextStyles.cardSubtitle,
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
