// ═══════════════════════════════════════════════════════════════
// Session Timeline Widget — Compact Status List (Apple Reminders style)
// Clean list with colored status dots, dates, and status badges
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../i18n/app_localizations.dart';
import '../../models/mobile_models.dart';

class SessionTimelineWidget extends StatelessWidget {
  final List<SessionAttendance> sessions;
  final AppLocalizations l10n;
  final bool showUpcoming;
  final bool showPast;

  const SessionTimelineWidget({
    super.key,
    required this.sessions,
    required this.l10n,
    this.showUpcoming = true,
    this.showPast = true,
  });

  @override
  Widget build(BuildContext context) {
    final upcomingSessions =
        sessions.where((s) => s.sessionDate.isAfter(DateTime.now())).toList()
          ..sort((a, b) => a.sessionDate.compareTo(b.sessionDate));

    final pastSessions =
        sessions.where((s) => s.sessionDate.isBefore(DateTime.now())).toList()
          ..sort((a, b) => b.sessionDate.compareTo(a.sessionDate));

    final hasAnySessions = (showUpcoming && upcomingSessions.isNotEmpty) ||
        (showPast && pastSessions.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.sessionTimeline,
                style: GoogleFonts.spaceGrotesk(
                  color: MobileColors.darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (hasAnySessions)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: MobileColors.darkSurface2,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${upcomingSessions.length + pastSessions.length}',
                    style: GoogleFonts.outfit(
                      color: MobileColors.darkText2,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Upcoming Sessions
        if (showUpcoming && upcomingSessions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
            child: Text(
              l10n.upcomingSessions.toUpperCase(),
              style: GoogleFonts.outfit(
                color: MobileColors.darkText3,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),
          ...upcomingSessions.asMap().entries.map((entry) {
            final index = entry.key;
            final session = entry.value;
            final isLast = index == upcomingSessions.length - 1;
            return _SessionListTile(
              session: session,
              isLast: isLast,
              l10n: l10n,
            );
          }),
          const SizedBox(height: 20),
        ],

        // Past Sessions
        if (showPast && pastSessions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
            child: Text(
              l10n.pastSessions.toUpperCase(),
              style: GoogleFonts.outfit(
                color: MobileColors.darkText3,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),
          ...pastSessions.asMap().entries.map((entry) {
            final index = entry.key;
            final session = entry.value;
            final isLast = index == pastSessions.length - 1;
            return _SessionListTile(
              session: session,
              isLast: isLast,
              l10n: l10n,
            );
          }),
        ],

        // Empty State
        if (!hasAnySessions)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: Center(
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: MobileColors.darkSurface2,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.calendar_today_rounded,
                      color: MobileColors.darkText3,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noSessionsRecorded,
                    style: GoogleFonts.outfit(
                      color: MobileColors.darkText3,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SessionListTile extends StatelessWidget {
  final SessionAttendance session;
  final bool isLast;
  final AppLocalizations l10n;

  const _SessionListTile({
    required this.session,
    required this.isLast,
    required this.l10n,
  });

  Color _getStatusColor() {
    switch (session.status) {
      case SessionStatus.attended:
        return MobileColors.success;
      case SessionStatus.noShow:
      case SessionStatus.unexcused:
        return MobileColors.danger;
      case SessionStatus.excused:
        return MobileColors.warning;
      case SessionStatus.cancelled:
        return MobileColors.darkText3;
      case SessionStatus.scheduled:
        return MobileColors.primary;
      default:
        return MobileColors.info;
    }
  }

  String _getStatusText() {
    switch (session.status) {
      case SessionStatus.attended:
        return l10n.sessionAttended;
      case SessionStatus.noShow:
        return l10n.sessionNoShow;
      case SessionStatus.excused:
        return l10n.sessionExcused;
      case SessionStatus.unexcused:
        return l10n.sessionUnexcused;
      case SessionStatus.cancelled:
        return l10n.sessionCancelled;
      case SessionStatus.scheduled:
        return l10n.scheduled;
      default:
        return session.status.label;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Status dot + connector line
          SizedBox(
            width: 20,
            child: Column(
              children: [
                // Status dot
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.3),
                      width: 3,
                    ),
                  ),
                ),
                // Connector line
                if (!isLast)
                  Container(
                    width: 1.5,
                    height: 40,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          statusColor.withValues(alpha: 0.4),
                          statusColor.withValues(alpha: 0.05),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Right: Content
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side: date + session info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDate(session.sessionDate),
                          style: GoogleFonts.outfit(
                            color: MobileColors.darkText,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Session #${session.sessionId.substring(0, session.sessionId.length.clamp(0, 6))}',
                          style: GoogleFonts.outfit(
                            color: MobileColors.darkText3,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (session.reason != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            session.reason!,
                            style: GoogleFonts.outfit(
                              color: MobileColors.darkText3,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Right side: status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _getStatusText(),
                      style: GoogleFonts.outfit(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);

    if (difference.inDays == 0) {
      return l10n.today;
    } else if (difference.inDays == 1) {
      return l10n.tomorrow;
    } else if (difference.inDays == -1) {
      return l10n.yesterday;
    } else if (difference.inDays.abs() <= 7) {
      return '${date.day}/${date.month}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
