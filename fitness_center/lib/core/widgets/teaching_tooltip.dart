import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../config/onboarding_data.dart';

class TeachingTooltip extends StatefulWidget {
  final OnboardingStep step;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onSkip;
  final VoidCallback? onDontShowAgain;
  final bool isDark;

  const TeachingTooltip({
    super.key,
    required this.step,
    required this.currentStep,
    required this.totalSteps,
    required this.onNext,
    required this.onPrevious,
    required this.onSkip,
    this.onDontShowAgain,
    this.isDark = true,
  });

  @override
  State<TeachingTooltip> createState() => _TeachingTooltipState();
}

class _TeachingTooltipState extends State<TeachingTooltip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void didUpdateWidget(TeachingTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = widget.isDark ? AppColors.darkSurface : Colors.white;
    final textColor =
        widget.isDark ? AppColors.darkText : AppColors.lightText;
    final textColor3 =
        widget.isDark ? AppColors.darkText3 : AppColors.lightText3;
    final borderColor =
        widget.isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(textColor, isArabic),
              _buildContent(textColor, textColor3, isArabic),
              _buildProgressIndicator(),
              _buildActions(borderColor, isArabic),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color textColor, bool isArabic) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          if (widget.step.icon != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(widget.step.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? widget.step.titleAr : widget.step.title,
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Step ${widget.currentStep + 1} of ${widget.totalSteps}',
                  style: GoogleFonts.inter(
                    color: AppColors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.onSkip,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.darkText3.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.darkText3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(Color textColor, Color textColor3, bool isArabic) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Text(
        isArabic ? widget.step.descriptionAr : widget.step.description,
        style: GoogleFonts.inter(
          color: textColor3,
          fontSize: 13,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: List.generate(widget.totalSteps, (index) {
          final isActive = index == widget.currentStep;
          final isCompleted = index < widget.currentStep;
          return Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isCompleted || isActive
                    ? AppColors.accent
                    : AppColors.darkText3.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActions(Color borderColor, bool isArabic) {
    final isLastStep = widget.currentStep >= widget.totalSteps - 1;
    final isFirstStep = widget.currentStep == 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              if (!isFirstStep)
                Expanded(
                  child: TextButton(
                    onPressed: widget.onPrevious,
                    child: Text(
                      isArabic ? 'السابق' : 'Previous',
                      style: GoogleFonts.inter(
                        color: AppColors.darkText3,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              if (!isFirstStep) const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: widget.onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isLastStep
                        ? (isArabic ? 'إنهاء' : 'Finish')
                        : (isArabic ? 'التالي' : 'Next'),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (widget.onDontShowAgain != null) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: widget.onDontShowAgain,
              child: Text(
                isArabic ? 'لا تُظهر هذا مرة أخرى' : "Don't show again",
                style: GoogleFonts.inter(
                  color: AppColors.darkText3,
                  fontSize: 11,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
