// ═══════════════════════════════════════════════════════════════
// Trainer Schedule Screen — Enhanced with Stats, Quick Actions, Search
// Real-time data integration with advanced filtering
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/utils/app_feedback.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';

class TrainerScheduleScreen extends ConsumerStatefulWidget {
  const TrainerScheduleScreen({super.key});
  @override
  ConsumerState<TrainerScheduleScreen> createState() =>
      _TrainerScheduleScreenState();
}

class _TrainerScheduleScreenState extends ConsumerState<TrainerScheduleScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  DateTime? _selectedDate;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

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
    _selectedDate = DateTime.now();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showAddSessionDialog(BuildContext context) {
    HapticHelper.light();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MobileColors.darkSurface,
        title: Text(
          'Add New Session',
          style: GoogleFonts.inter(
            color: MobileColors.darkText,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Session creation dialog will be implemented with full form fields.',
          style: GoogleFonts.inter(color: MobileColors.darkText3),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: MobileColors.darkText3),
            ),
          ),
          TextButton(
            onPressed: () {
              HapticHelper.light();
              Navigator.pop(context);
              AppFeedback.info(
                context,
                'Session creation is available from the admin dashboard.',
              );
            },
            child: Text(
              'Add',
              style: GoogleFonts.inter(color: MobileColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Schedule',
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Trainer Stats
            _TrainerStatsCard(trainerId: user?.id ?? ''),
            const SizedBox(height: 24),

            // Quick Actions
            _QuickActionsRow(
              onAddSession: () {
                _showAddSessionDialog(context);
              },
              onViewCalendar: () {
                HapticHelper.light();
                // Navigate to calendar view
              },
              onMessages: () {
                HapticHelper.light();
                // Navigate to messages
              },
            ),
            const SizedBox(height: 24),

            // Search & Filter
            _SearchFilterBar(
              controller: _searchController,
              onFilterTap: () {
                // Show filter options
                HapticHelper.light();
              },
            ),
            const SizedBox(height: 24),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  if (user != null) {
                    ref.invalidate(scheduleSessionsProvider);
                  }
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: MobileColors.primary,
                backgroundColor: MobileColors.darkSurface,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date selector
                        Text(
                          'Select Date',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _DateSelector(
                          selectedDate: _selectedDate,
                          onDateSelected: (date) {
                            setState(() => _selectedDate = date);
                            HapticHelper.light();
                          },
                        ),
                        const SizedBox(height: 32),

                        // Today's sessions
                        Text(
                          'Today\'s Sessions',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _TodaySessions(l10n: l10n, searchQuery: _searchQuery),
                        const SizedBox(height: 32),

                        // Upcoming sessions
                        Text(
                          'Upcoming Sessions',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _UpcomingSessions(
                          l10n: l10n,
                          searchQuery: _searchQuery,
                        ),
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
    final dates = List.generate(14, (i) => now.add(Duration(days: i)));

    return SizedBox(
      height: 80,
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
          final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 64,
              decoration: BoxDecoration(
                color: isSelected
                    ? MobileColors.primary
                    : MobileColors.darkSurface2,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayNames[date.weekday - 1],
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF051424).withValues(alpha: 0.7)
                          : MobileColors.darkText3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? const Color(0xFF051424)
                          : MobileColors.darkText3,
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

// ─── Today's Sessions ──────────────────────────────────────
class _TodaySessions extends ConsumerWidget {
  final AppLocalizations l10n;
  final String searchQuery;
  const _TodaySessions({required this.l10n, required this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(mobileAuthProvider);
    if (user == null) return const SizedBox();

    final sessionsAsync = ref.watch(scheduleSessionsProvider);
    return sessionsAsync.when(
      loading: () => SkeletonCard(height: 120),
      error: (e, _) => Text(
        l10n.error,
        style: GoogleFonts.inter(color: MobileColors.danger),
      ),
      data: (sessions) {
        final today = DateTime.now();
        final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final todayName = dayNames[today.weekday - 1];
        final todaySessions = sessions.where((session) {
          final matchesDay = session.dayOfWeek == todayName;
          final matchesSearch =
              searchQuery.isEmpty ||
              (session.className?.toLowerCase().contains(searchQuery) ??
                  false) ||
              (session.branch?.toLowerCase().contains(searchQuery) ?? false);
          return matchesDay && matchesSearch;
        }).toList();

        if (todaySessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: MobileColors.darkSurface2,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.event_busy_rounded,
                    color: MobileColors.darkText3,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    searchQuery.isEmpty
                        ? 'No sessions scheduled for today'
                        : 'No sessions match your search',
                    style: GoogleFonts.inter(color: MobileColors.darkText3),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: todaySessions
              .asMap()
              .entries
              .map(
                (entry) => StaggeredAnimation(
                  index: entry.key,
                  totalItems: todaySessions.length,
                  delay: const Duration(milliseconds: 60),
                  child: _SessionCard(session: entry.value, l10n: l10n),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

// ─── Upcoming Sessions ─────────────────────────────────────
class _UpcomingSessions extends ConsumerWidget {
  final AppLocalizations l10n;
  final String searchQuery;
  const _UpcomingSessions({required this.l10n, required this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(scheduleSessionsProvider);
    return sessionsAsync.when(
      loading: () => SkeletonCard(height: 120),
      error: (e, _) => Text(
        l10n.error,
        style: GoogleFonts.inter(color: MobileColors.danger),
      ),
      data: (sessions) {
        final today = DateTime.now();
        final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final todayName = dayNames[today.weekday - 1];
        final upcomingSessions = sessions
            .where((session) {
              final isUpcoming = session.dayOfWeek != todayName;
              final matchesSearch =
                  searchQuery.isEmpty ||
                  (session.className?.toLowerCase().contains(searchQuery) ??
                      false) ||
                  (session.branch?.toLowerCase().contains(searchQuery) ??
                      false);
              return isUpcoming && matchesSearch;
            })
            .take(5)
            .toList();

        if (upcomingSessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: MobileColors.darkSurface2,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    color: MobileColors.darkText3,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    searchQuery.isEmpty
                        ? 'No upcoming sessions'
                        : 'No sessions match your search',
                    style: GoogleFonts.inter(color: MobileColors.darkText3),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: upcomingSessions
              .asMap()
              .entries
              .map(
                (entry) => StaggeredAnimation(
                  index: entry.key,
                  totalItems: upcomingSessions.length,
                  delay: const Duration(milliseconds: 60),
                  child: _SessionCard(session: entry.value, l10n: l10n),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

// ─── Session Card ─────────────────────────────────────────
class _SessionCard extends StatelessWidget {
  final dynamic session;
  final AppLocalizations l10n;

  const _SessionCard({required this.session, required this.l10n});

  @override
  Widget build(BuildContext context) {
    // Mock client data - will be replaced with real data from members table
    final clientName = session['client_name'] ?? 'Client Name';
    final clientAvatar = session['client_avatar'] ?? '';
    final attendanceStatus = session['attendance_status'] ?? 'Confirmed';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: MobileColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      session.startTime ?? '--:--',
                      style: GoogleFonts.inter(
                        color: MobileColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      session.endTime ?? '--:--',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.className ?? 'Session',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.branch ?? 'Gym',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.person_rounded,
                          color: MobileColors.darkText3,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          clientName,
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText3,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getAttendanceColor(
                    attendanceStatus,
                  ).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  attendanceStatus,
                  style: GoogleFonts.inter(
                    color: _getAttendanceColor(attendanceStatus),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: MobileColors.darkSurface3,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer_rounded,
                      color: MobileColors.darkText3,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${session.durationMinutes ?? 45} min',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: MobileColors.darkSurface3,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.people_rounded,
                      color: MobileColors.darkText3,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${session.enrolled ?? 0}/${session.capacity ?? 10}',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.edit_rounded,
                  color: MobileColors.info,
                  size: 16,
                ),
                onPressed: () {
                  HapticHelper.light();
                  AppFeedback.info(context, 'Edit session from admin dashboard.');
                },
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(
                  Icons.delete_rounded,
                  color: MobileColors.danger,
                  size: 16,
                ),
                onPressed: () {
                  HapticHelper.light();
                  AppFeedback.info(
                    context,
                    'Cancel session from admin dashboard.',
                  );
                },
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getAttendanceColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return MobileColors.success;
      case 'pending':
        return MobileColors.warning;
      case 'cancelled':
        return MobileColors.danger;
      default:
        return MobileColors.info;
    }
  }
}

// ─── Trainer Stats Card ───────────────────────────────────
class _TrainerStatsCard extends ConsumerWidget {
  final String trainerId;
  const _TrainerStatsCard({required this.trainerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(membersByCoachProvider(trainerId));
    final sessionsAsync = ref.watch(scheduleSessionsProvider);
    final reviewsAsync = ref.watch(reviewsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassContainer(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            membersAsync.when(
              loading: () => _TrainerStatItem(
                icon: Icons.people_rounded,
                value: '-',
                label: 'Clients',
                color: MobileColors.primary,
              ),
              error: (_, __) => _TrainerStatItem(
                icon: Icons.people_rounded,
                value: '-',
                label: 'Clients',
                color: MobileColors.primary,
              ),
              data: (members) => _TrainerStatItem(
                icon: Icons.people_rounded,
                value: members.length.toString(),
                label: 'Clients',
                color: MobileColors.primary,
              ),
            ),
            const SizedBox(width: 16),
            sessionsAsync.when(
              loading: () => _TrainerStatItem(
                icon: Icons.fitness_center_rounded,
                value: '-',
                label: 'Sessions',
                color: MobileColors.success,
              ),
              error: (_, __) => _TrainerStatItem(
                icon: Icons.fitness_center_rounded,
                value: '-',
                label: 'Sessions',
                color: MobileColors.success,
              ),
              data: (sessions) => _TrainerStatItem(
                icon: Icons.fitness_center_rounded,
                value: sessions.length.toString(),
                label: 'Sessions',
                color: MobileColors.success,
              ),
            ),
            const SizedBox(width: 16),
            reviewsAsync.when(
              loading: () => _TrainerStatItem(
                icon: Icons.star_rounded,
                value: '-',
                label: 'Rating',
                color: MobileColors.warning,
              ),
              error: (_, __) => _TrainerStatItem(
                icon: Icons.star_rounded,
                value: '-',
                label: 'Rating',
                color: MobileColors.warning,
              ),
              data: (reviews) {
                final trainerReviews = reviews
                    .where((r) => r['trainer_id'] == trainerId)
                    .toList();
                if (trainerReviews.isEmpty) {
                  return _TrainerStatItem(
                    icon: Icons.star_rounded,
                    value: 'N/A',
                    label: 'Rating',
                    color: MobileColors.warning,
                  );
                }
                final avgRating =
                    trainerReviews.fold<double>(
                      0,
                      (sum, r) => sum + (r['rating'] as num? ?? 0),
                    ) /
                    trainerReviews.length;
                return _TrainerStatItem(
                  icon: Icons.star_rounded,
                  value: avgRating.toStringAsFixed(1),
                  label: 'Rating',
                  color: MobileColors.warning,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrainerStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _TrainerStatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface3,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Actions Row ────────────────────────────────────
class _QuickActionsRow extends StatelessWidget {
  final VoidCallback onAddSession;
  final VoidCallback onViewCalendar;
  final VoidCallback onMessages;
  const _QuickActionsRow({
    required this.onAddSession,
    required this.onViewCalendar,
    required this.onMessages,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _QuickActionButton(
            icon: Icons.add_circle_rounded,
            label: 'Add Session',
            color: MobileColors.primary,
            onTap: onAddSession,
          ),
          const SizedBox(width: 12),
          _QuickActionButton(
            icon: Icons.calendar_today_rounded,
            label: 'View Calendar',
            color: MobileColors.info,
            onTap: onViewCalendar,
          ),
          const SizedBox(width: 12),
          _QuickActionButton(
            icon: Icons.message_rounded,
            label: 'Messages',
            color: MobileColors.success,
            onTap: onMessages,
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedTapCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: MobileColors.darkSurface2,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Search Filter Bar ───────────────────────────────────
class _SearchFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onFilterTap;
  const _SearchFilterBar({required this.controller, required this.onFilterTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: MobileColors.darkSurface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: MobileColors.darkText3,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search sessions...',
                        hintStyle: GoogleFonts.inter(
                          color: MobileColors.darkText3,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onFilterTap,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: MobileColors.darkSurface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.filter_list_rounded,
                color: MobileColors.primary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
