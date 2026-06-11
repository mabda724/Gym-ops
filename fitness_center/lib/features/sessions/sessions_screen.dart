import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/cinematic_theme.dart';
import '../../core/models/session.dart';
import '../../core/models/member.dart';
import '../../core/services/session_service.dart';
import '../../core/widgets/cinematic_lighting.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/config/theme.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';

class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  final SessionService _sessionService = SessionService();
  List<TrainingSession> _sessions = [];
  List<Branch> _branches = [];
  Branch? _selectedBranch;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final sessions = await _sessionService.getAllSessions();
      final branches = await _sessionService.getActiveBranches();
      setState(() {
        _sessions = sessions;
        _branches = branches;
        if (branches.isNotEmpty) {
          _selectedBranch = branches.first;
        }
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  Future<void> _checkInMember(String memberId) async {
    if (_selectedBranch == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a branch')),
      );
      return;
    }

    try {
      await _sessionService.checkInMember(memberId, _selectedBranch!.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member checked in successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error checking in member: $e')),
        );
      }
    }
  }

  Future<void> _checkOutMember(String sessionId) async {
    try {
      await _sessionService.checkOutMember(sessionId);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member checked out successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error checking out member: $e')),
        );
      }
    }
  }

  Future<void> _cancelSession(String sessionId) async {
    try {
      await _sessionService.cancelSession(sessionId);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session cancelled')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cancelling session: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.sessions,
      autoStart: true,
      child: CinematicLighting(
      primaryColor: CinematicColors.neonCyan,
      secondaryColor: CinematicColors.neonPurple,
      enableParticles: false,
      enableOrbLighting: false,
      child: Scaffold(
        backgroundColor: isDark ? CinematicColors.cinematicBg : CinematicColors.cinematicLightBg,
        appBar: AppBar(
          title: Text(
            'Training Sessions',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(ResponsiveBuilder.isMobile(context) ? 16 : 32),
          child: Column(
            children: [
              // Branch filter
              GlassmorphismContainer(
                opacity: 0.1,
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Text(
                      'Branch:',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<Branch>(
                        value: _selectedBranch,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.location_on_rounded),
                        ),
                        items: _branches.map((branch) {
                          return DropdownMenuItem(
                            value: branch,
                            child: Text(branch.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedBranch = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _loadData,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Refresh'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CinematicColors.neonCyan,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Active sessions
              Text(
                'Active Sessions',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 600,
                child: _loading
                    ? const ScreenSkeleton(kpiCount: 2, showTable: false)
                    : _sessions.isEmpty
                        ? Center(
                            child: StateWidget(
                              type: StateType.empty,
                              message: 'No sessions found',
                              subMessage: 'Sessions will appear here when scheduled.',
                            ),
                          )
                        : ListView.builder(
                            itemCount: _sessions.length,
                            itemBuilder: (context, index) {
                              final session = _sessions[index];
                              return _buildSessionCard(session, isDark);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildSessionCard(TrainingSession session, bool isDark) {
    final isActive = session.status == 'active';
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassmorphismContainer(
        opacity: 0.1,
        padding: const EdgeInsets.all(20),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isActive
                          ? CinematicColors.neonGreen.withValues(alpha: 0.1)
                          : CinematicColors.neonPink.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isActive ? Icons.access_time_rounded : Icons.check_circle_rounded,
                      color: isActive ? CinematicColors.neonGreen : CinematicColors.neonPink,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Member ID: ${session.memberId}',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                        ),
                    ),
                      Text(
                        'Branch ID: ${session.branchId}',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? CinematicColors.neonGreen.withValues(alpha: 0.1)
                      : CinematicColors.neonPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? CinematicColors.neonGreen.withValues(alpha: 0.3)
                        : CinematicColors.neonPink.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  isActive ? 'Active' : session.status.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? CinematicColors.neonGreen : CinematicColors.neonPink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 16,
                color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
              ),
              const SizedBox(width: 8),
              Text(
                'Check-in: ${_formatDateTime(session.checkInTime)}',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                ),
              ),
              if (session.checkOutTime != null) ...[
                const SizedBox(width: 24),
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                ),
                const SizedBox(width: 8),
                Text(
                  'Check-out: ${_formatDateTime(session.checkOutTime!)}',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                  ),
                ),
              ],
            ],
          ),
          if (session.duration != Duration.zero) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.timer_rounded,
                  size: 16,
                  color: CinematicColors.neonCyan,
                ),
                const SizedBox(width: 8),
                Text(
                  'Duration: ${_formatDuration(session.duration)}',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: CinematicColors.neonCyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          if (session.notes != null && session.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              session.notes!,
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: isDark ? CinematicColors.cinematicDarkText3 : CinematicColors.cinematicLightText3,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              if (isActive) ...[
                ElevatedButton.icon(
                  onPressed: () => _checkOutMember(session.id),
                  icon: const Icon(Icons.exit_to_app_rounded),
                  label: const Text('Check Out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CinematicColors.neonGreen,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _cancelSession(session.id),
                  icon: const Icon(Icons.cancel_rounded),
                  label: const Text('Cancel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CinematicColors.neonPink,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}
