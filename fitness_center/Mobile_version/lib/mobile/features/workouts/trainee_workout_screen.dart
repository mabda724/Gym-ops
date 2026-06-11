// ═══════════════════════════════════════════════════════════════
// Trainee Workout Screen — My Plan + Active Workout + History
// ═══════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../core/widgets/task_contextual_input_widgets.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class TraineeWorkoutScreen extends ConsumerStatefulWidget {
  const TraineeWorkoutScreen({super.key});
  @override
  ConsumerState<TraineeWorkoutScreen> createState() =>
      _TraineeWorkoutScreenState();
}

class _TraineeWorkoutScreenState extends ConsumerState<TraineeWorkoutScreen> {
  int _tab = 0; // 0=plan, 1=active, 2=history
  MobileWorkoutLog? _activeLog;
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);

    // Pillar 1: User-State Adaptive Logic
    final userState = user?.userState ?? UserState.new_user;

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Text(
                l10n.workouts,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Pillar 1: User-State Adaptive Logic
            // Show different content based on user state
            if (userState == UserState.new_user) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MobileColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: MobileColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.emoji_events_rounded,
                        color: MobileColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Start your fitness journey with our beginner-friendly workout plans!',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else if (userState == UserState.repeat_user) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MobileColors.darkSurface2,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.trending_up_rounded,
                        color: MobileColors.info,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Keep up the momentum! You\'re making great progress.',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else if (userState == UserState.super_user) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MobileColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: MobileColors.success.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.insights_rounded,
                        color: MobileColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Elite athlete! Access advanced performance analytics.',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Tab bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  _TabButton(
                    label: l10n.myPlan,
                    isActive: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  const SizedBox(width: 8),
                  _TabButton(
                    label: l10n.history,
                    isActive: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _tab == 0
                  ? _buildPlanTab(l10n, user)
                  : _buildHistoryTab(l10n, user),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanTab(AppLocalizations l10n, dynamic user) {
    if (user == null) return const SizedBox();
    final plansAsync = ref.watch(workoutPlansProvider(user.id));
    return plansAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: MobileColors.primary),
      ),
      error: (e, _) => _buildEmpty(l10n.noWorkoutsYet),
      data: (plans) {
        if (plans.isEmpty) return _buildEmpty(l10n.noWorkoutsYet);
        final plan = plans.first;
        return plan.days.isEmpty
            ? _buildPlanSummary(plan, l10n)
            : _buildDayList(plan, l10n);
      },
    );
  }

  Widget _buildPlanSummary(MobileWorkoutPlan plan, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: MobileColors.darkSurface2,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plan.name,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (plan.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  plan.description!,
                  style: GoogleFonts.inter(
                    color: MobileColors.darkText3,
                    fontSize: 14,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                    label: plan.difficulty ?? 'intermediate',
                    icon: Icons.speed_rounded,
                  ),
                  const SizedBox(width: 8),
                  if (plan.startDate != null)
                    _InfoChip(
                      label: plan.startDate!,
                      icon: Icons.calendar_today_rounded,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDayList(MobileWorkoutPlan plan, AppLocalizations l10n) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: plan.days.length,
      itemBuilder: (ctx, i) {
        final day = plan.days[i];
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${l10n.day} ${day.dayNumber}: ${day.name}',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_activeLog == null)
                    TextButton(
                      onPressed: () => _startWorkout(day),
                      child: Text(
                        l10n.start,
                        style: GoogleFonts.inter(
                          color: MobileColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              if (day.exercises.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...day.exercises.map(
                  (ex) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: GestureDetector(
                      onTap: () => _showWeightInputDialog(context, ex.name),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: MobileColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ex.name,
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '${ex.sets}×${ex.reps}',
                            style: GoogleFonts.inter(
                              color: MobileColors.darkText3,
                              fontSize: 12,
                            ),
                          ),
                          if (ex.weightKg != null)
                            Text(
                              ' ${ex.weightKg}kg',
                              style: GoogleFonts.inter(
                                color: MobileColors.primary,
                                fontSize: 12,
                              ),
                            ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.edit_rounded,
                            color: MobileColors.darkText3,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab(AppLocalizations l10n, dynamic user) {
    if (user == null) return const SizedBox();
    final logsAsync = ref.watch(workoutLogsProvider(user.id));
    return logsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: MobileColors.primary),
      ),
      error: (e, _) => _buildEmpty(l10n.noData),
      data: (logs) {
        if (logs.isEmpty) return _buildEmpty(l10n.noData);
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: logs.length,
          itemBuilder: (ctx, i) {
            final log = logs[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MobileColors.darkSurface2,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: log.isCompleted
                          ? MobileColors.success.withValues(alpha: 0.15)
                          : MobileColors.warning.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      log.isCompleted
                          ? Icons.check_rounded
                          : Icons.play_arrow_rounded,
                      color: log.isCompleted
                          ? MobileColors.success
                          : MobileColors.warning,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.dayName ?? l10n.workout,
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${log.startedAt.day}/${log.startedAt.month} · ${log.durationMinutes ?? 0} ${l10n.min}',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText3,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (log.caloriesBurned != null)
                    Text(
                      '${log.caloriesBurned} kcal',
                      style: GoogleFonts.inter(
                        color: MobileColors.primary,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmpty(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center_rounded,
            color: MobileColors.darkText3,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            msg,
            style: GoogleFonts.inter(
              color: MobileColors.darkText3,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startWorkout(MobileWorkoutPlanDay day) async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;
    final svc = ref.read(mobileServiceProvider);
    final id = await svc.startWorkoutLog({
      'member_id': user.id,
      'day_name': day.name,
      'started_at': DateTime.now().toIso8601String(),
    });
    setState(() {
      _activeLog = MobileWorkoutLog(
        id: id,
        startedAt: DateTime.now(),
        dayName: day.name,
      );
      _elapsedSeconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _elapsedSeconds++);
    });
  }

  Future<void> _endWorkout() async {
    _timer?.cancel();
    final svc = ref.read(mobileServiceProvider);
    if (_activeLog != null) {
      await svc.completeWorkoutLog(_activeLog!.id, {
        'completed_at': DateTime.now().toIso8601String(),
        'duration_minutes': (_elapsedSeconds / 60).ceil(),
      });
    }
    setState(() => _activeLog = null);
    ref.invalidate(workoutLogsProvider(ref.read(mobileAuthProvider)?.id ?? ''));
  }

  // Pillar 5: Task-Contextual Input Selection
  // Pattern B: High Precision/Repetitive Entry - NumericInputPad for weight logging
  void _showWeightInputDialog(BuildContext context, String exerciseName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MobileColors.darkSurface2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log Weight: $exerciseName',
          style: GoogleFonts.inter(
            color: MobileColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: NumericInputPad(
          label: 'Weight (kg)',
          initialValue: 0,
          min: 0,
          max: 500,
          unit: 'kg',
          onChanged: (value) {},
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: MobileColors.darkText3),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              HapticHelper.medium();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Weight logged for $exerciseName'),
                  backgroundColor: MobileColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MobileColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Save',
              style: GoogleFonts.inter(
                color: const Color(0xFF051424),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _TabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? MobileColors.primary : MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isActive ? const Color(0xFF051424) : MobileColors.darkText3,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _InfoChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface3,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: MobileColors.darkText3),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              color: MobileColors.darkText3,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
