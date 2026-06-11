// ═══════════════════════════════════════════════════════════════
// Trainer Programs Screen — Create and manage workout programs
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';

class TrainerProgramsScreen extends ConsumerStatefulWidget {
  const TrainerProgramsScreen({super.key});
  @override
  ConsumerState<TrainerProgramsScreen> createState() =>
      _TrainerProgramsScreenState();
}

class _TrainerProgramsScreenState extends ConsumerState<TrainerProgramsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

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

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Programs',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AnimatedTapCard(
                    onTap: _showCreateProgramDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: MobileColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.add_rounded,
                            color: const Color(0xFF051424),
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Create',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF051424),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  if (user != null) {
                    ref.invalidate(trainerWorkoutPlansProvider(user.id));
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
                        // Programs list
                        if (user != null)
                          _ProgramsList(trainerId: user.id, l10n: l10n)
                        else
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: MobileColors.darkSurface2,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(
                                'Please login to view programs',
                                style: GoogleFonts.inter(
                                  color: MobileColors.darkText3,
                                ),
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

  void _showCreateProgramDialog() {
    HapticHelper.medium();
    showDialog(
      context: context,
      builder: (context) => _CreateProgramDialog(onSave: _createProgram),
    );
  }

  Future<void> _createProgram({
    required String name,
    required String description,
    required String category,
    required int durationWeeks,
  }) async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;

    try {
      final svc = ref.read(mobileServiceProvider);
      await svc.createWorkoutPlanSimple(
        trainerId: user.id,
        name: name,
        description: description,
        category: category,
        durationWeeks: durationWeeks,
      );

      HapticHelper.heavy();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Program created successfully!'),
            backgroundColor: MobileColors.success,
          ),
        );
        ref.invalidate(trainerWorkoutPlansProvider(user.id));
      }
    } catch (e) {
      HapticHelper.medium();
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

// ─── Programs List ─────────────────────────────────────────
class _ProgramsList extends ConsumerWidget {
  final String trainerId;
  final AppLocalizations l10n;
  const _ProgramsList({required this.trainerId, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programsAsync = ref.watch(trainerWorkoutPlansProvider(trainerId));
    return programsAsync.when(
      loading: () => SkeletonCard(height: 120),
      error: (e, _) => Text(
        l10n.error,
        style: GoogleFonts.inter(color: MobileColors.danger),
      ),
      data: (programs) {
        if (programs.isEmpty) {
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
                    Icons.fitness_center_rounded,
                    color: MobileColors.darkText3,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No programs created yet',
                    style: GoogleFonts.inter(color: MobileColors.darkText3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap "Create" to start',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText3,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          children: programs
              .asMap()
              .entries
              .map(
                (entry) => StaggeredAnimation(
                  index: entry.key,
                  totalItems: programs.length,
                  delay: const Duration(milliseconds: 60),
                  child: _ProgramCard(program: entry.value),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

// ─── Program Card ──────────────────────────────────────────
class _ProgramCard extends StatelessWidget {
  final dynamic program;
  const _ProgramCard({required this.program});

  @override
  Widget build(BuildContext context) {
    return AnimatedTapCard(
      onTap: () {
        HapticHelper.light();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: MobileColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.fitness_center_rounded,
                color: MobileColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program['name'] ?? 'Program',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    program['category'] ?? 'General',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText3,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        color: MobileColors.darkText3,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${program['duration_weeks'] ?? 4} weeks',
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
            Icon(
              Icons.chevron_right_rounded,
              color: MobileColors.darkText3,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Create Program Dialog ───────────────────────────────────
class _CreateProgramDialog extends StatefulWidget {
  final Function({
    required String name,
    required String description,
    required String category,
    required int durationWeeks,
  })
  onSave;

  const _CreateProgramDialog({required this.onSave});

  @override
  State<_CreateProgramDialog> createState() => _CreateProgramDialogState();
}

class _CreateProgramDialogState extends State<_CreateProgramDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _selectedCategory;
  int _durationWeeks = 4;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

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
              'Create New Program',
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),

            // Program name
            Text(
              'Program Name',
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: GoogleFonts.inter(color: MobileColors.darkText),
              decoration: InputDecoration(
                hintText: 'e.g., Strength Training',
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

            // Category
            Text(
              'Category',
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CategoryChip(
                  label: 'Strength',
                  isSelected: _selectedCategory == 'strength',
                  onTap: () => setState(() => _selectedCategory = 'strength'),
                ),
                _CategoryChip(
                  label: 'Cardio',
                  isSelected: _selectedCategory == 'cardio',
                  onTap: () => setState(() => _selectedCategory = 'cardio'),
                ),
                _CategoryChip(
                  label: 'Flexibility',
                  isSelected: _selectedCategory == 'flexibility',
                  onTap: () =>
                      setState(() => _selectedCategory = 'flexibility'),
                ),
                _CategoryChip(
                  label: 'General',
                  isSelected: _selectedCategory == 'general',
                  onTap: () => setState(() => _selectedCategory = 'general'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              'Description',
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              style: GoogleFonts.inter(color: MobileColors.darkText),
              decoration: InputDecoration(
                hintText: 'Describe the program...',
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
              'Duration (weeks)',
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(12, (i) {
                final weeks = i + 1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _durationWeeks = weeks),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _durationWeeks == weeks
                            ? MobileColors.primary
                            : MobileColors.darkSurface3,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$weeks',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _durationWeeks == weeks
                              ? const Color(0xFF051424)
                              : MobileColors.darkText3,
                        ),
                      ),
                    ),
                  ),
                );
              }),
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
                    onPressed: () {
                      if (_nameController.text.trim().isEmpty ||
                          _selectedCategory == null) {
                        return;
                      }
                      widget.onSave(
                        name: _nameController.text.trim(),
                        description: _descriptionController.text.trim(),
                        category: _selectedCategory!,
                        durationWeeks: _durationWeeks,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MobileColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Create',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF051424),
                        fontWeight: FontWeight.w600,
                      ),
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

// ─── Category Chip ─────────────────────────────────────────
class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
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
            color: isSelected
                ? const Color(0xFF051424)
                : MobileColors.darkText3,
          ),
        ),
      ),
    );
  }
}
