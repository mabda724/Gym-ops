// ═══════════════════════════════════════════════════════════════
// Trainer Reviews Screen — View and respond to client reviews
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../providers/mobile_providers.dart';

class TrainerReviewsScreen extends ConsumerStatefulWidget {
  const TrainerReviewsScreen({super.key});
  @override
  ConsumerState<TrainerReviewsScreen> createState() => _TrainerReviewsScreenState();
}

class _TrainerReviewsScreenState extends ConsumerState<TrainerReviewsScreen>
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
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic);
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
              child: Text(
                'Reviews',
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
                        // Rating summary
                        _RatingSummary(l10n: l10n),
                        const SizedBox(height: 32),

                        // Reviews list
                        Text(
                          'Recent Reviews',
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _ReviewsList(l10n: l10n),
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

// ─── Rating Summary ─────────────────────────────────────────
class _RatingSummary extends StatelessWidget {
  final AppLocalizations l10n;
  const _RatingSummary({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Overall rating
          Column(
            children: [
              Text(
                '4.8',
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: List.generate(5, (i) => Icon(
                  Icons.star_rounded,
                  color: i < 4 ? MobileColors.warning : MobileColors.darkSurface3,
                  size: 20,
                )),
              ),
              const SizedBox(height: 4),
              Text(
                '128 reviews',
                style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              children: [
                _RatingBar(label: '5', value: 0.7, percentage: '70%'),
                const SizedBox(height: 8),
                _RatingBar(label: '4', value: 0.2, percentage: '20%'),
                const SizedBox(height: 8),
                _RatingBar(label: '3', value: 0.05, percentage: '5%'),
                const SizedBox(height: 8),
                _RatingBar(label: '2', value: 0.03, percentage: '3%'),
                const SizedBox(height: 8),
                _RatingBar(label: '1', value: 0.02, percentage: '2%'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Rating Bar ─────────────────────────────────────────────
class _RatingBar extends StatelessWidget {
  final String label;
  final double value;
  final String percentage;
  const _RatingBar({required this.label, required this.value, required this.percentage});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: MobileColors.darkSurface3,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: Container(
                decoration: BoxDecoration(
                  color: MobileColors.warning,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          percentage,
          style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
        ),
      ],
    );
  }
}

// ─── Reviews List ───────────────────────────────────────────
class _ReviewsList extends ConsumerWidget {
  final AppLocalizations l10n;
  const _ReviewsList({required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(reviewsProvider);
    return reviewsAsync.when(
      loading: () => SkeletonCard(height: 120),
      error: (e, _) => Text(l10n.error, style: GoogleFonts.inter(color: MobileColors.danger)),
      data: (reviews) {
        if (reviews.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: MobileColors.darkSurface2,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.star_rounded, color: MobileColors.darkText3, size: 32),
                  const SizedBox(height: 8),
                  Text('No reviews yet', style: GoogleFonts.inter(color: MobileColors.darkText3)),
                  const SizedBox(height: 8),
                  Text(
                    'Reviews will appear here when clients leave feedback',
                    style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          children: reviews.asMap().entries.map((entry) => StaggeredAnimation(
            index: entry.key,
            totalItems: reviews.length,
            delay: const Duration(milliseconds: 60),
            child: _ReviewCard(review: entry.value),
          )).toList(),
        );
      },
    );
  }
}

// ─── Review Card ────────────────────────────────────────────
class _ReviewCard extends StatelessWidget {
  final dynamic review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: MobileColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.person_rounded, color: MobileColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review['member_name'] ?? 'Client',
                      style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      review['date'] ?? 'Recently',
                      style: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (i) => Icon(
                  Icons.star_rounded,
                  color: i < (review['rating'] ?? 5) ? MobileColors.warning : MobileColors.darkSurface3,
                  size: 16,
                )),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review['comment'] ?? 'Great session!',
            style: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.reply_rounded, size: 16),
                  label: Text('Reply'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MobileColors.primary,
                    side: BorderSide(color: MobileColors.primary.withValues(alpha: 0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
