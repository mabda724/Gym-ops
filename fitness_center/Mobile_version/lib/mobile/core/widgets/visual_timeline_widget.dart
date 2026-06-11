// ═══════════════════════════════════════════════════════════════
// Visual Timeline Widget
// Implements Pillar 3: Post-Purchase & Post-Action Reassurance
// Provides clear, linear visual timelines for order/service progress
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';

class VisualTimelineWidget extends StatelessWidget {
  final List<TimelineStep> steps;
  final String? title;
  final String? subtitle;

  const VisualTimelineWidget({
    super.key,
    required this.steps,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText3,
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 20),
          ],
          ...steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final isLast = index == steps.length - 1;

            return _TimelineStepItem(
              step: step,
              isLast: isLast,
              stepNumber: index + 1,
            );
          }),
        ],
      ),
    );
  }
}

class TimelineStep {
  final String title;
  final String? description;
  final String? timestamp;
  final TimelineStatus status;
  final String? actorName;
  final String? actorAvatar;
  final String? actionLabel;

  TimelineStep({
    required this.title,
    this.description,
    this.timestamp,
    this.status = TimelineStatus.pending,
    this.actorName,
    this.actorAvatar,
    this.actionLabel,
  });
}

enum TimelineStatus { completed, inProgress, pending, failed }

class _TimelineStepItem extends StatelessWidget {
  final TimelineStep step;
  final bool isLast;
  final int stepNumber;

  const _TimelineStepItem({
    required this.step,
    required this.isLast,
    required this.stepNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        _TimelineIndicator(status: step.status, stepNumber: stepNumber),

        const SizedBox(width: 16),

        // Step content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                step.title,
                style: GoogleFonts.inter(
                  color: step.status == TimelineStatus.completed
                      ? MobileColors.darkText
                      : step.status == TimelineStatus.failed
                      ? MobileColors.danger
                      : MobileColors.darkText3,
                  fontSize: 14,
                  fontWeight: step.status == TimelineStatus.inProgress
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),

              if (step.description != null) ...[
                const SizedBox(height: 4),
                Text(
                  step.description!,
                  style: GoogleFonts.inter(
                    color: MobileColors.darkText3,
                    fontSize: 12,
                  ),
                ),
              ],

              if (step.timestamp != null) ...[
                const SizedBox(height: 4),
                Text(
                  step.timestamp!,
                  style: GoogleFonts.inter(
                    color: MobileColors.darkText3,
                    fontSize: 11,
                  ),
                ),
              ],

              // Actor information (Humanization Rule)
              if (step.actorName != null) ...[
                const SizedBox(height: 8),
                _ActorInfo(
                  name: step.actorName!,
                  avatar: step.actorAvatar,
                  actionLabel: step.actionLabel,
                ),
              ],

              if (!isLast) const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineIndicator extends StatelessWidget {
  final TimelineStatus status;
  final int stepNumber;

  const _TimelineIndicator({required this.status, required this.stepNumber});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    switch (status) {
      case TimelineStatus.completed:
        color = MobileColors.success;
        icon = Icons.check_rounded;
        break;
      case TimelineStatus.inProgress:
        color = MobileColors.primary;
        icon = Icons.circle_rounded;
        break;
      case TimelineStatus.pending:
        color = MobileColors.darkText3;
        icon = Icons.circle_outlined;
        break;
      case TimelineStatus.failed:
        color = MobileColors.danger;
        icon = Icons.close_rounded;
        break;
    }

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: status == TimelineStatus.inProgress
                ? MobileColors.primary.withValues(alpha: 0.2)
                : MobileColors.darkSurface3,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(child: Icon(icon, color: color, size: 16)),
        ),
        if (status != TimelineStatus.completed) ...[
          const SizedBox(height: 8),
          Container(width: 2, height: 24, color: MobileColors.darkBorder),
        ],
      ],
    );
  }
}

class _ActorInfo extends StatelessWidget {
  final String name;
  final String? avatar;
  final String? actionLabel;

  const _ActorInfo({required this.name, this.avatar, this.actionLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface3,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (avatar != null) ...[
            CircleAvatar(radius: 16, backgroundImage: NetworkImage(avatar!)),
            const SizedBox(width: 8),
          ] else ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: MobileColors.primary,
              child: Text(
                name.substring(0, 1).toUpperCase(),
                style: GoogleFonts.inter(
                  color: const Color(0xFF051424),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            name,
            style: GoogleFonts.inter(
              color: MobileColors.darkText,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: MobileColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                actionLabel!,
                style: GoogleFonts.inter(
                  color: const Color(0xFF051424),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
