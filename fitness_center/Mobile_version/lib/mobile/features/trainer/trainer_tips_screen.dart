// ═══════════════════════════════════════════════════════════════
// Trainer Tips Screen — Create and share fitness tips with clients
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';

class TrainerTipsScreen extends ConsumerStatefulWidget {
  const TrainerTipsScreen({super.key});
  @override
  ConsumerState<TrainerTipsScreen> createState() => _TrainerTipsScreenState();
}

class _TrainerTipsScreenState extends ConsumerState<TrainerTipsScreen>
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
                    'Tips',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AnimatedTapCard(
                    onTap: _showCreateTipDialog,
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
                        // Tips list
                        _TipsList(l10n: l10n),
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

  void _showCreateTipDialog() {
    HapticHelper.medium();
    showDialog(
      context: context,
      builder: (context) => _CreateTipDialog(onSave: _createTip),
    );
  }

  Future<void> _createTip({
    required String title,
    required String content,
    required String category,
  }) async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;

    try {
      final svc = ref.read(mobileServiceProvider);
      await svc.createTip(
        trainerId: user.id,
        title: title,
        content: content,
        category: category,
      );

      HapticHelper.heavy();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tip created successfully!'),
            backgroundColor: MobileColors.success,
          ),
        );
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

// ─── Tips List ─────────────────────────────────────────────
class _TipsList extends ConsumerWidget {
  final AppLocalizations l10n;
  const _TipsList({required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tipsAsync = ref.watch(tipsProvider);
    return tipsAsync.when(
      loading: () => SkeletonCard(height: 120),
      error: (e, _) => Text(
        l10n.error,
        style: GoogleFonts.inter(color: MobileColors.danger),
      ),
      data: (tips) {
        if (tips.isEmpty) {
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
                    Icons.lightbulb_rounded,
                    color: MobileColors.darkText3,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No tips created yet',
                    style: GoogleFonts.inter(color: MobileColors.darkText3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap "Create" to share your knowledge',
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
          children: tips
              .asMap()
              .entries
              .map(
                (entry) => StaggeredAnimation(
                  index: entry.key,
                  totalItems: tips.length,
                  delay: const Duration(milliseconds: 60),
                  child: _TipCard(tip: entry.value),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

// ─── Tip Card ──────────────────────────────────────────────
class _TipCard extends StatelessWidget {
  final dynamic tip;
  const _TipCard({required this.tip});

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
                color: MobileColors.info.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.lightbulb_rounded,
                color: MobileColors.info,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tip['title'] ?? 'Tip',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tip['category'] ?? 'General',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText3,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tip['content'] ?? '',
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText3,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

// ─── Create Tip Dialog ───────────────────────────────────────
class _CreateTipDialog extends StatefulWidget {
  final Function({
    required String title,
    required String content,
    required String category,
  })
  onSave;

  const _CreateTipDialog({required this.onSave});

  @override
  State<_CreateTipDialog> createState() => _CreateTipDialogState();
}

class _CreateTipDialogState extends State<_CreateTipDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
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
              'Create New Tip',
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              'Title',
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              style: GoogleFonts.inter(color: MobileColors.darkText),
              decoration: InputDecoration(
                hintText: 'e.g., Protein intake after workout',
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
                  label: 'Nutrition',
                  isSelected: _selectedCategory == 'nutrition',
                  onTap: () => setState(() => _selectedCategory = 'nutrition'),
                ),
                _CategoryChip(
                  label: 'Exercise',
                  isSelected: _selectedCategory == 'exercise',
                  onTap: () => setState(() => _selectedCategory = 'exercise'),
                ),
                _CategoryChip(
                  label: 'Recovery',
                  isSelected: _selectedCategory == 'recovery',
                  onTap: () => setState(() => _selectedCategory = 'recovery'),
                ),
                _CategoryChip(
                  label: 'General',
                  isSelected: _selectedCategory == 'general',
                  onTap: () => setState(() => _selectedCategory = 'general'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Content
            Text(
              'Content',
              style: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _contentController,
              maxLines: 4,
              style: GoogleFonts.inter(color: MobileColors.darkText),
              decoration: InputDecoration(
                hintText: 'Write your tip here...',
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
                      if (_titleController.text.trim().isEmpty ||
                          _contentController.text.trim().isEmpty ||
                          _selectedCategory == null) {
                        return;
                      }
                      widget.onSave(
                        title: _titleController.text.trim(),
                        content: _contentController.text.trim(),
                        category: _selectedCategory!,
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
