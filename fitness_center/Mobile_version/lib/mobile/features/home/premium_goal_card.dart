import 'dart:ui';
import 'package:flutter/material.dart';
import 'premium_dashboard_theme.dart';
import 'premium_glass_widgets.dart';
import 'premium_dashboard_models.dart';

class PremiumGoalCard extends StatelessWidget {
  final GoalModel goal;
  final VoidCallback? onTap;

  const PremiumGoalCard({super.key, required this.goal, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24).copyWith(top: 32),
      child: AnimatedFadeIn(
        delay: const Duration(milliseconds: 400),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 170,
            decoration: BoxDecoration(
              gradient: PremiumDashboardColors.tealDarkGlow,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: PremiumDashboardColors.tealPrimary.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      // Left side - Progress info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              goal.title,
                              style: PremiumDashboardTextStyles.cardTitle
                                  .copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            // Calorie count
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${goal.current}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(
                                    '/ ${goal.target} ${goal.unit}',
                                    style: PremiumDashboardTextStyles
                                        .cardSubtitle
                                        .copyWith(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Progress Bar
                            Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: FractionallySizedBox(
                                  widthFactor: goal.progress,
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          PremiumDashboardColors.tealSecondary,
                                          PremiumDashboardColors.tealPrimary,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Motivational text
                            Text(
                              goal.motivationalText,
                              style: PremiumDashboardTextStyles.cardSubtitle
                                  .copyWith(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Right side - Circular Progress
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Background circle
                            SizedBox(
                              width: 80,
                              height: 80,
                              child: CircularProgressIndicator(
                                value: 1.0,
                                strokeWidth: 8,
                                backgroundColor: Colors.white.withOpacity(0.2),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.transparent,
                                ),
                              ),
                            ),
                            // Progress circle
                            SizedBox(
                              width: 80,
                              height: 80,
                              child: CircularProgressIndicator(
                                value: goal.progress,
                                strokeWidth: 8,
                                backgroundColor: Colors.transparent,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  PremiumDashboardColors.tealSecondary,
                                ),
                              ),
                            ),
                            // Percentage text
                            Text(
                              '${(goal.progress * 100).toInt()}%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
