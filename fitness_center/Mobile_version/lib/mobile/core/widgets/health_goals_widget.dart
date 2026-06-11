// ═══════════════════════════════════════════════════════════════
// Health Goals Widget — Weight tracking & fitness goals management
// Shows progress toward various fitness goals with visual indicators
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../i18n/app_localizations.dart';
import '../../models/mobile_models.dart';

class HealthGoalsWidget extends StatelessWidget {
  final List<FitnessGoalTarget> goals;
  final List<HealthRecord> healthRecords;
  final AppLocalizations l10n;

  const HealthGoalsWidget({
    super.key,
    required this.goals,
    required this.healthRecords,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Weight Tracking Card
        _buildWeightTrackingCard(),
        const SizedBox(height: 16),

        // Goals Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l10n.fitnessGoals,
            style: GoogleFonts.spaceGrotesk(
              color: MobileColors.darkText,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Goals Grid
        ...goals.map((goal) => _buildGoalCard(goal)).toList(),
      ],
    );
  }

  Widget _buildWeightTrackingCard() {
    final latestWeight =
        healthRecords.where((r) => r.metric == HealthMetric.weight).toList()
          ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    final currentWeight = latestWeight.isNotEmpty
        ? latestWeight.first.value
        : 0.0;
    final targetWeight = goals.isNotEmpty ? goals.first.targetValue : 0.0;

    final weightProgress = targetWeight > 0
        ? ((targetWeight - currentWeight) / targetWeight).abs()
        : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            MobileColors.primary.withValues(alpha: 0.1),
            MobileColors.info.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: MobileColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.healthTracking,
                style: GoogleFonts.spaceGrotesk(
                  color: MobileColors.darkText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: MobileColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'kg',
                  style: GoogleFonts.inter(
                    color: MobileColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Weight Display
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.currentWeight,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${currentWeight.toStringAsFixed(1)} kg',
                      style: GoogleFonts.spaceGrotesk(
                        color: MobileColors.darkText,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 60, color: MobileColors.darkBorder),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.targetWeight,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${targetWeight.toStringAsFixed(1)} kg',
                      style: GoogleFonts.spaceGrotesk(
                        color: MobileColors.primary,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.progress,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText2,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${(weightProgress * 100).toInt()}%',
                    style: GoogleFonts.inter(
                      color: MobileColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: MobileColors.darkBg,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: weightProgress.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [MobileColors.primary, MobileColors.info],
                      ),
                      borderRadius: BorderRadius.circular(4),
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

  Color _getGoalColor(FitnessGoal goalType, bool isAchieved, bool isExpired) {
    if (isAchieved) return MobileColors.success;
    if (isExpired) return MobileColors.danger;
    switch (goalType) {
      case FitnessGoal.weightLoss:
        return MobileColors.warning;
      case FitnessGoal.muscleGain:
        return MobileColors.info;
      case FitnessGoal.strength:
        return MobileColors.purple;
      case FitnessGoal.endurance:
        return MobileColors.primary;
      default:
        return MobileColors.info;
    }
  }

  IconData _getGoalIcon(FitnessGoal goalType) {
    switch (goalType) {
      case FitnessGoal.weightLoss:
        return Icons.monitor_weight_rounded;
      case FitnessGoal.muscleGain:
        return Icons.fitness_center_rounded;
      case FitnessGoal.strength:
        return Icons.gpp_good_rounded;
      case FitnessGoal.endurance:
        return Icons.directions_run_rounded;
      case FitnessGoal.bodyComposition:
        return Icons.balance_rounded;
      case FitnessGoal.flexibility:
        return Icons.self_improvement_rounded;
      default:
        return Icons.track_changes_rounded;
    }
  }

  Widget _buildGoalCard(FitnessGoalTarget goal) {
    final goalProgress = goal.progress;
    final isAchieved = goal.isAchieved;
    final isExpired = DateTime.now().isAfter(goal.targetDate) && !isAchieved;
    final goalColor = _getGoalColor(goal.goalType, isAchieved, isExpired);
    final goalIcon = _getGoalIcon(goal.goalType);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: goalColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: goalColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(goalIcon, color: goalColor, size: 24),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.goalType.label,
                  style: GoogleFonts.spaceGrotesk(
                    color: MobileColors.darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${goal.currentValue.toStringAsFixed(1)} / ${goal.targetValue.toStringAsFixed(1)}',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isAchieved
                            ? MobileColors.success
                            : isExpired
                            ? MobileColors.danger
                            : goalColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isAchieved
                            ? l10n.fitnessAchieved
                            : isExpired
                            ? l10n.fitnessExpired
                            : l10n.progress,
                        style: GoogleFonts.inter(
                          color: isAchieved || isExpired
                              ? Colors.white
                              : goalColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Progress Bar
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: MobileColors.darkBg,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: goalProgress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: goalColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
