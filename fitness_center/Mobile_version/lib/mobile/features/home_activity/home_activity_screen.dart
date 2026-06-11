// ═══════════════════════════════════════════════════════════════
// Home Activity Screen — Track home workouts and activities
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';

class HomeActivityScreen extends ConsumerStatefulWidget {
  const HomeActivityScreen({super.key});
  @override
  ConsumerState<HomeActivityScreen> createState() => _HomeActivityScreenState();
}

class _HomeActivityScreenState extends ConsumerState<HomeActivityScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _activityController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _selectedActivityType;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _activityController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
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
                'Home Activity',
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  if (user != null) {
                    ref.invalidate(workoutLogsProvider(user.id));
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
                        // Add activity button
                        AnimatedTapCard(
                          onTap: _showAddActivityDialog,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  MobileColors.primary.withValues(alpha: 0.2),
                                  MobileColors.primary.withValues(alpha: 0.05),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: MobileColors.primary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: MobileColors.primary.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.add_rounded, color: MobileColors.primary, size: 28),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Add Home Activity',
                                        style: GoogleFonts.inter(
                                          color: MobileColors.darkText,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'Log your home workouts and activities',
                                        style: GoogleFonts.inter(
                                          color: MobileColors.darkText3,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right_rounded, color: MobileColors.darkText3, size: 20),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Recent activities
                        Text(
                          'Recent Activities',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (user != null)
                          _RecentActivities(memberId: user.id, l10n: l10n)
                        else
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: MobileColors.darkSurface2,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(
                                'Please login to view activities',
                                style: GoogleFonts.inter(color: MobileColors.darkText3),
                              ),
                            ),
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

  void _showAddActivityDialog() {
    HapticHelper.medium();
    showDialog(
      context: context,
      builder: (context) => _AddActivityDialog(
        activityController: _activityController,
        durationController: _durationController,
        notesController: _notesController,
        selectedActivityType: _selectedActivityType,
        onActivityTypeSelected: (type) => setState(() => _selectedActivityType = type),
        onSave: _saveActivity,
      ),
    );
  }

  Future<void> _saveActivity() async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;

    final activity = _activityController.text.trim();
    final duration = _durationController.text.trim();
    final notes = _notesController.text.trim();

    if (activity.isEmpty || duration.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please fill in activity and duration'),
            backgroundColor: MobileColors.danger,
          ),
        );
      }
      return;
    }

    try {
      final svc = ref.read(mobileServiceProvider);
      await svc.createWorkoutLog(
        memberId: user.id,
        activityType: _selectedActivityType ?? 'home',
        activityName: activity,
        duration: int.tryParse(duration) ?? 30,
        notes: notes.isNotEmpty ? notes : null,
      );

      HapticHelper.heavy();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activity logged successfully!'),
            backgroundColor: MobileColors.success,
          ),
        );
        _activityController.clear();
        _durationController.clear();
        _notesController.clear();
        setState(() => _selectedActivityType = null);
        ref.invalidate(workoutLogsProvider(user.id));
      }
    } catch (e) {
      HapticHelper.error();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred. Please try again.'),
            backgroundColor: MobileColors.danger,
          ),
        );
      }
    }
  }
}

// ─── Recent Activities ─────────────────────────────────────
class _RecentActivities extends ConsumerWidget {
  final String memberId;
  final AppLocalizations l10n;
  const _RecentActivities({required this.memberId, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(workoutLogsProvider(memberId));
    return logsAsync.when(
      loading: () => SkeletonCard(height: 80),
      error: (e, _) => Text(l10n.error, style: GoogleFonts.inter(color: MobileColors.danger)),
      data: (logs) {
        final homeLogs = logs.where((log) => log.activityType == 'home').toList();
        if (homeLogs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: MobileColors.darkSurface2,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.home_work_rounded, color: MobileColors.darkText3, size: 32),
                  const SizedBox(height: 8),
                  Text('No home activities logged yet', style: GoogleFonts.inter(color: MobileColors.darkText3)),
                ],
              ),
            ),
          );
        }
        return Column(
          children: homeLogs.take(5).map((log) => _ActivityCard(log: log)).toList(),
        );
      },
    );
  }
}

// ─── Activity Card ─────────────────────────────────────────
class _ActivityCard extends StatelessWidget {
  final dynamic log;
  const _ActivityCard({required this.log});

  @override
  Widget build(BuildContext context) {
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
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: MobileColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.home_work_rounded, color: MobileColors.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log['activity_name'] ?? 'Home Activity',
                  style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '${log['duration']} min',
                  style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: MobileColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Logged',
              style: GoogleFonts.inter(color: MobileColors.success, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Add Activity Dialog ───────────────────────────────────
class _AddActivityDialog extends StatefulWidget {
  final TextEditingController activityController;
  final TextEditingController durationController;
  final TextEditingController notesController;
  final String? selectedActivityType;
  final Function(String) onActivityTypeSelected;
  final VoidCallback onSave;

  const _AddActivityDialog({
    required this.activityController,
    required this.durationController,
    required this.notesController,
    required this.selectedActivityType,
    required this.onActivityTypeSelected,
    required this.onSave,
  });

  @override
  State<_AddActivityDialog> createState() => _AddActivityDialogState();
}

class _AddActivityDialogState extends State<_AddActivityDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: MobileColors.darkSurface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Home Activity',
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),

            // Activity type
            Text(
              'Activity Type',
              style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ActivityTypeChip(
                  label: 'Cardio',
                  isSelected: widget.selectedActivityType == 'cardio',
                  onTap: () => widget.onActivityTypeSelected('cardio'),
                ),
                _ActivityTypeChip(
                  label: 'Strength',
                  isSelected: widget.selectedActivityType == 'strength',
                  onTap: () => widget.onActivityTypeSelected('strength'),
                ),
                _ActivityTypeChip(
                  label: 'Yoga',
                  isSelected: widget.selectedActivityType == 'yoga',
                  onTap: () => widget.onActivityTypeSelected('yoga'),
                ),
                _ActivityTypeChip(
                  label: 'Stretching',
                  isSelected: widget.selectedActivityType == 'stretching',
                  onTap: () => widget.onActivityTypeSelected('stretching'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Activity name
            Text(
              'Activity Name',
              style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: widget.activityController,
              style: GoogleFonts.inter(color: MobileColors.darkText),
              decoration: InputDecoration(
                hintText: 'e.g., Morning run, Home workout',
                hintStyle: GoogleFonts.inter(color: MobileColors.darkText3),
                filled: true,
                fillColor: MobileColors.darkSurface3,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Duration
            Text(
              'Duration (minutes)',
              style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: widget.durationController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.inter(color: MobileColors.darkText),
              decoration: InputDecoration(
                hintText: 'e.g., 30',
                hintStyle: GoogleFonts.inter(color: MobileColors.darkText3),
                filled: true,
                fillColor: MobileColors.darkSurface3,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            Text(
              'Notes (optional)',
              style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: widget.notesController,
              maxLines: 3,
              style: GoogleFonts.inter(color: MobileColors.darkText),
              decoration: InputDecoration(
                hintText: 'Any additional notes...',
                hintStyle: GoogleFonts.inter(color: MobileColors.darkText3),
                filled: true,
                fillColor: MobileColors.darkSurface3,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.inter(color: MobileColors.darkText3),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: widget.onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MobileColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Save',
                      style: GoogleFonts.inter(color: const Color(0xFF051424), fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Activity Type Chip ────────────────────────────────────
class _ActivityTypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ActivityTypeChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? MobileColors.primary : MobileColors.darkSurface3,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? const Color(0xFF051424) : MobileColors.darkText3,
          ),
        ),
      ),
    );
  }
}
