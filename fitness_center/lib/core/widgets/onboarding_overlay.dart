import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/onboarding_data.dart';
import '../config/theme.dart';
import '../services/onboarding_service.dart';
import 'onboarding_provider.dart';
import 'teaching_tooltip.dart';

class OnboardingOverlay extends ConsumerWidget {
  final OnboardingTutorial tutorial;
  final bool autoStart;
  final Widget child;

  const OnboardingOverlay({
    super.key,
    required this.tutorial,
    required this.child,
    this.autoStart = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Set dark mode
    Future.microtask(() {
      ref.read(onboardingProvider.notifier).setDarkMode(isDark);
    });

    // Auto-start on first visit
    if (autoStart && !onboarding.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final shouldShow =
            await OnboardingService.shouldShowTutorial(tutorial);
        if (shouldShow && context.mounted) {
          ref.read(onboardingProvider.notifier).startTutorial(tutorial);
        }
      });
    }

    return Stack(
      children: [
        child,
        if (onboarding.isActive && onboarding.currentTutorial == tutorial)
          _buildOverlay(context, ref, onboarding, isDark),
      ],
    );
  }

  Widget _buildOverlay(
    BuildContext context,
    WidgetRef ref,
    OnboardingState onboarding,
    bool isDark,
  ) {
    return AnimatedOpacity(
      opacity: onboarding.isActive ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Center(
          child: TeachingTooltip(
            step: onboarding.currentSteps[onboarding.currentStep],
            currentStep: onboarding.currentStep,
            totalSteps: onboarding.currentSteps.length,
            isDark: isDark,
            onNext: () {
              ref.read(onboardingProvider.notifier).nextStep();
            },
            onPrevious: () {
              ref.read(onboardingProvider.notifier).previousStep();
            },
            onSkip: () {
              ref.read(onboardingProvider.notifier).skipTutorial();
            },
            onDontShowAgain: () {
              _showDontShowDialog(context, ref);
            },
          ),
        ),
      ),
    );
  }

  void _showDontShowDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Disable Tutorials?',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will disable all onboarding tutorials across the app. You can re-enable them later from Settings.',
          style: GoogleFonts.inter(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(onboardingProvider.notifier).setDontShowAgain(true);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
            ),
            child: const Text('Disable All'),
          ),
        ],
      ),
    );
  }
}

/// Help button that starts a tutorial for the current screen
class OnboardingHelpButton extends ConsumerWidget {
  final OnboardingTutorial tutorial;

  const OnboardingHelpButton({
    super.key,
    required this.tutorial,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: Icon(
        Icons.help_outline_rounded,
        color: AppColors.accent,
        size: 20,
      ),
      tooltip: 'Show Tutorial',
      onPressed: () {
        ref.read(onboardingProvider.notifier).startTutorial(tutorial);
      },
    );
  }
}

/// Shows a small onboarding indicator for first-time visitors
class OnboardingFirstVisitIndicator extends ConsumerWidget {
  final OnboardingTutorial tutorial;

  const OnboardingFirstVisitIndicator({
    super.key,
    required this.tutorial,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final isCompleted = onboarding.completedTutorials[tutorial] ?? false;

    if (isCompleted || onboarding.globalDontShow) {
      return const SizedBox.shrink();
    }

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}
