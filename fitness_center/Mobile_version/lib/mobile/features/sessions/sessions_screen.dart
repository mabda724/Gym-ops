// ═══════════════════════════════════════════════════════════════
// Sessions Screen — 3 Booking Scenarios
// 1. Trainer Subscription (PT included)
// 2. Request PT (single session)
// 3. Self-Training (no trainer)
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});
  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  SessionType _selectedSessionType = SessionType.personal;
  String? _selectedCoachId;
  DateTime? _selectedDate;
  String? _selectedTime;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);
    final coachesAsync = ref.watch(coachesProvider);

    // Determine which scenario to show based on subscription
    final hasTrainer = user?.raw['coach_id'] != null;

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                l10n.sessions,
                style: GoogleFonts.spaceGrotesk(
                  color: MobileColors.darkText,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Session Type Selector
            _SessionTypeSelector(
              selectedType: _selectedSessionType,
              hasTrainer: hasTrainer,
              onTypeSelected: (type) {
                setState(() {
                  _selectedSessionType = type;
                  _selectedCoachId = null;
                  _selectedDate = null;
                  _selectedTime = null;
                });
                HapticHelper.light();
              },
            ),
            const SizedBox(height: 20),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  ref.invalidate(coachesProvider);
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: MobileColors.primary,
                backgroundColor: MobileColors.darkSurface,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Upcoming sessions
                        Text(
                          l10n.upcomingSessions,
                          style: GoogleFonts.spaceGrotesk(
                            color: MobileColors.darkText,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _UpcomingSessions(l10n: l10n),
                        const SizedBox(height: 24),

                        // Booking section based on type
                        _buildBookingSection(l10n, coachesAsync, user),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingSection(
    AppLocalizations l10n,
    AsyncValue<List<MobileCoach>> coachesAsync,
    dynamic user,
  ) {
    switch (_selectedSessionType) {
      case SessionType.personal:
      case SessionType.requestPT:
        return _buildPersonalTrainingSection(l10n, coachesAsync, user);
      case SessionType.selfTraining:
        return _buildSelfTrainingSection(l10n);
      case SessionType.group:
        return const SizedBox();
    }
  }

  // ─── Scenario 1 & 2: Personal Training / Request PT ─────
  Widget _buildPersonalTrainingSection(
    AppLocalizations l10n,
    AsyncValue<List<MobileCoach>> coachesAsync,
    dynamic user,
  ) {
    final isRequest = _selectedSessionType == SessionType.requestPT;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Info banner for PT sessions
        if (isRequest)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MobileColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: MobileColors.warning.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: MobileColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.requestPTInfo,
                    style: GoogleFonts.outfit(
                      color: MobileColors.darkText,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Select coach
        Text(
          l10n.selectTrainer,
          style: GoogleFonts.outfit(
            color: MobileColors.darkText2,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        coachesAsync.when(
          loading: () => SkeletonCard(height: 100),
          error: (e, _) => Text(
            l10n.errorLoadingTrainers,
            style: GoogleFonts.outfit(color: MobileColors.danger),
          ),
          data: (coaches) {
            if (coaches.isEmpty) {
              return _EmptyState(
                icon: Icons.person_off_rounded,
                message: l10n.noTrainersHint,
              );
            }
            return Column(
              children: coaches
                  .asMap()
                  .entries
                  .map(
                    (entry) => _CoachCard(
                      coach: entry.value,
                      isSelected: _selectedCoachId == entry.value.id,
                      onTap: () {
                        setState(() => _selectedCoachId = entry.value.id);
                        HapticHelper.light();
                      },
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 20),

        // Select date
        if (_selectedCoachId != null) ...[
          Text(
            l10n.selectDate,
            style: GoogleFonts.outfit(
              color: MobileColors.darkText2,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _DateSelector(
            selectedDate: _selectedDate,
            onDateSelected: (date) {
              setState(() => _selectedDate = date);
              HapticHelper.light();
            },
          ),
          const SizedBox(height: 20),

          // Select time
          Text(
            l10n.selectTime,
            style: GoogleFonts.outfit(
              color: MobileColors.darkText2,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _TimeSelector(
            selectedTime: _selectedTime,
            onTimeSelected: (time) {
              setState(() => _selectedTime = time);
              HapticHelper.light();
            },
          ),
          const SizedBox(height: 20),

          // Book button
          _BookButton(
            isEnabled: _selectedDate != null && _selectedTime != null && !_isBooking,
            isLoading: _isBooking,
            label: isRequest ? l10n.requestTrainer : l10n.bookSessionAction,
            onTap: _bookSession,
          ),
        ],
      ],
    );
  }

  // ─── Scenario 3: Self Training ──────────────────────────
  Widget _buildSelfTrainingSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Self-training info
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: MobileColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: MobileColors.success.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.fitness_center_rounded,
                color: MobileColors.success,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(
                    l10n.selfTrainingInfo,
                  style: GoogleFonts.outfit(
                    color: MobileColors.darkText,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Start self-training button
        GestureDetector(
          onTap: () => _startSelfTraining(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  MobileColors.success,
                  MobileColors.success.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_arrow_rounded,
                  color: MobileColors.darkTextOnPrimary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.startSelfTraining,
                  style: GoogleFonts.outfit(
                    color: MobileColors.darkTextOnPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _bookSession() async {
    final user = ref.read(mobileAuthProvider);
    final svc = ref.read(mobileServiceProvider);
    final l10n = AppLocalizations.of(context);

    if (user == null || _selectedCoachId == null || _selectedDate == null || _selectedTime == null) {
      return;
    }

    setState(() => _isBooking = true);

    try {
      await svc.bookSession(
        traineeId: user.id,
        trainerId: _selectedCoachId!,
        date: _selectedDate!,
        time: _selectedTime!,
      );

      HapticHelper.heavy();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
              _selectedSessionType == SessionType.requestPT
                  ? l10n.requestSentAwaiting
                  : l10n.sessionBookedSuccess,
            ),
            backgroundColor: MobileColors.success,
          ),
        );
        setState(() {
          _selectedCoachId = null;
          _selectedDate = null;
          _selectedTime = null;
          _isBooking = false;
        });
      }
    } catch (e) {
      HapticHelper.medium();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.error),
            backgroundColor: MobileColors.danger,
          ),
        );
        setState(() => _isBooking = false);
      }
    }
  }

  void _startSelfTraining() {
    final l10n = AppLocalizations.of(context);
    HapticHelper.heavy();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.selfTrainingStarted),
        backgroundColor: MobileColors.success,
      ),
    );
  }
}

// ─── Session Type Selector ─────────────────────────────────
class _SessionTypeSelector extends StatelessWidget {
  final SessionType selectedType;
  final bool hasTrainer;
  final Function(SessionType) onTypeSelected;

  const _SessionTypeSelector({
    required this.selectedType,
    required this.hasTrainer,
    required this.onTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _SessionTypeCard(
            type: SessionType.personal,
            icon: Icons.person_rounded,
            label: 'Personal\nTraining',
            isSelected: selectedType == SessionType.personal,
            onTap: () => onTypeSelected(SessionType.personal),
          ),
          const SizedBox(width: 10),
          _SessionTypeCard(
            type: SessionType.requestPT,
            icon: Icons.request_quote_rounded,
            label: 'Request\nTrainer',
            isSelected: selectedType == SessionType.requestPT,
            onTap: () => onTypeSelected(SessionType.requestPT),
          ),
          const SizedBox(width: 10),
          _SessionTypeCard(
            type: SessionType.selfTraining,
            icon: Icons.fitness_center_rounded,
            label: 'Self\nTraining',
            isSelected: selectedType == SessionType.selfTraining,
            onTap: () => onTypeSelected(SessionType.selfTraining),
          ),
        ],
      ),
    );
  }
}

class _SessionTypeCard extends StatelessWidget {
  final SessionType type;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SessionTypeCard({
    required this.type,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? MobileColors.primary : MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? MobileColors.primary : MobileColors.darkBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? MobileColors.darkTextOnPrimary : MobileColors.darkText2,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.outfit(
                color: isSelected ? MobileColors.darkTextOnPrimary : MobileColors.darkText2,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Upcoming Sessions ─────────────────────────────────────
class _UpcomingSessions extends ConsumerWidget {
  final AppLocalizations l10n;
  const _UpcomingSessions({required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox();

    final sessionsAsync = ref.watch(traineeSessionsProvider(user.id));
    return sessionsAsync.when(
      loading: () => SkeletonCard(height: 80),
      error: (e, _) => Text(
        l10n.error,
        style: GoogleFonts.outfit(color: MobileColors.danger),
      ),
      data: (sessions) {
        if (sessions.isEmpty) {
          return _EmptyState(
            icon: Icons.event_available_rounded,
            message: l10n.noUpcomingSessions,
            ctaLabel: l10n.bookFirstSession,
            onCtaTap: () {
              HapticHelper.light();
              // Scroll to booking section or switch to a booking tab
            },
          );
        }
        return Column(
          children: sessions
              .take(3)
              .map((session) => _SessionCard(session: session, l10n: l10n))
              .toList(),
        );
      },
    );
  }
}

// ─── Session Card ──────────────────────────────────────────
class _SessionCard extends StatelessWidget {
  final dynamic session;
  final AppLocalizations l10n;
  const _SessionCard({required this.session, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: MobileColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.person_rounded,
              color: MobileColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session['trainer_name'] ?? l10n.trainer,
                  style: GoogleFonts.outfit(
                    color: MobileColors.darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${session['date']} at ${session['time']}',
                  style: GoogleFonts.outfit(
                    color: MobileColors.darkText3,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: MobileColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Confirmed',
              style: GoogleFonts.outfit(
                color: MobileColors.success,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Coach Card ────────────────────────────────────────────
class _CoachCard extends StatelessWidget {
  final MobileCoach coach;
  final bool isSelected;
  final VoidCallback onTap;

  const _CoachCard({
    required this.coach,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedTapCard(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? MobileColors.primary.withValues(alpha: 0.15)
              : MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(14),
          border: isSelected
              ? Border.all(color: MobileColors.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: MobileColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.person_rounded,
                color: MobileColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coach.fullName,
                    style: GoogleFonts.outfit(
                      color: MobileColors.darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (coach.specialization != null)
                    Text(
                      coach.specialization!,
                      style: GoogleFonts.outfit(
                        color: MobileColors.darkText3,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: MobileColors.warning,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        coach.rating?.toStringAsFixed(1) ?? 'N/A',
                        style: GoogleFonts.outfit(
                          color: MobileColors.darkText3,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${coach.clientCount} clients',
                        style: GoogleFonts.outfit(
                          color: MobileColors.darkText3,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: MobileColors.primary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Empty State ───────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? ctaLabel;
  final VoidCallback? onCtaTap;

  const _EmptyState({
    required this.icon,
    required this.message,
    this.ctaLabel,
    this.onCtaTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(icon, color: MobileColors.darkText3, size: 32),
            const SizedBox(height: 8),
            Text(
              message,
              style: GoogleFonts.outfit(color: MobileColors.darkText3, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            if (ctaLabel != null && onCtaTap != null) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onCtaTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: MobileColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MobileColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    ctaLabel!,
                    style: GoogleFonts.outfit(
                      color: MobileColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Book Button ───────────────────────────────────────────
class _BookButton extends StatelessWidget {
  final bool isEnabled;
  final bool isLoading;
  final String label;
  final VoidCallback onTap;

  const _BookButton({
    required this.isEnabled,
    required this.isLoading,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: isEnabled
              ? LinearGradient(
                  colors: [
                    MobileColors.primary,
                    MobileColors.primary.withValues(alpha: 0.8),
                  ],
                )
              : null,
          color: isEnabled ? null : MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(16),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Color(0xFF051424),
                  strokeWidth: 2,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.outfit(
                  color: isEnabled ? MobileColors.darkTextOnPrimary : MobileColors.darkText3,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}

// ─── Date Selector ─────────────────────────────────────────
class _DateSelector extends StatelessWidget {
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;

  const _DateSelector({
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dates = List.generate(7, (i) => now.add(Duration(days: i)));
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final date = dates[i];
          final isSelected =
              selectedDate != null &&
              date.day == selectedDate!.day &&
              date.month == selectedDate!.month &&
              date.year == selectedDate!.year;

          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 58,
              decoration: BoxDecoration(
                color: isSelected ? MobileColors.primary : MobileColors.darkSurface2,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayNames[date.weekday - 1],
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? MobileColors.darkTextOnPrimary.withValues(alpha: 0.7)
                          : MobileColors.darkText3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? MobileColors.darkTextOnPrimary : MobileColors.darkText3,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Time Selector ─────────────────────────────────────────
class _TimeSelector extends StatelessWidget {
  final String? selectedTime;
  final Function(String) onTimeSelected;

  const _TimeSelector({
    required this.selectedTime,
    required this.onTimeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final times = [
      '08:00', '09:00', '10:00', '11:00',
      '12:00', '13:00', '14:00', '15:00',
      '16:00', '17:00', '18:00', '19:00',
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: times.map((time) {
        final isSelected = selectedTime == time;
        return GestureDetector(
          onTap: () => onTimeSelected(time),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? MobileColors.primary : MobileColors.darkSurface2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              time,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? const Color(0xFF051424) : MobileColors.darkText3,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
