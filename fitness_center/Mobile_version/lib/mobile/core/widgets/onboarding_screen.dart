// ═══════════════════════════════════════════════════════════════
// Onboarding Screen — Premium first-run experience
// Animated, scrollable, with skip & proceed
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../i18n/app_localizations.dart';
import 'mobile_ui_utils.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animController;
  late Animation<double> _fadeIn;
  int _currentPage = 0;

  List<_OnboardingPageData> _pages(AppLocalizations l10n) => [
    _OnboardingPageData(
      icon: Icons.fitness_center_rounded,
      title: l10n.onboarding1Title,
      subtitle: l10n.onboarding1Subtitle,
      gradientColors: const [Color(0xFFD4FF00), Color(0xFFA3C700)],
    ),
    _OnboardingPageData(
      icon: Icons.restaurant_menu_rounded,
      title: l10n.onboarding2Title,
      subtitle: l10n.onboarding2Subtitle,
      gradientColors: const [Color(0xFF7BD0FF), Color(0xFF4A9BD9)],
    ),
    _OnboardingPageData(
      icon: Icons.emoji_events_rounded,
      title: l10n.onboarding3Title,
      subtitle: l10n.onboarding3Subtitle,
      gradientColors: const [Color(0xFF8B5CF6), Color(0xFF6D3BE0)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = _pages(l10n);

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticHelper.light();
                      widget.onComplete();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: MobileColors.darkSurface2,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: MobileColors.darkBorder,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        l10n.skip,
                        style: GoogleFonts.outfit(
                          color: MobileColors.darkText3,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) {
                  HapticHelper.light();
                  setState(() => _currentPage = i);
                },
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(
                    data: pages[index],
                    isActive: index == _currentPage,
                  );
                },
              ),
            ),

            // Dots + Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                children: [
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(pages.length, (i) {
                      final isActive = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? MobileColors.primary
                              : MobileColors.darkBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),

                  // Get Started / Next
                  GlowButton(
                    label: _currentPage == pages.length - 1
                        ? l10n.getStarted
                        : l10n.next,
                    icon: _currentPage == pages.length - 1
                        ? Icons.rocket_launch_rounded
                        : Icons.arrow_forward_rounded,
                    onPressed: () {
                      HapticHelper.medium();
                      if (_currentPage == pages.length - 1) {
                        widget.onComplete();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;
  final bool isActive;

  const _OnboardingPage({required this.data, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: isActive ? 0 : 20),
      child: Container(
        decoration: BoxDecoration(
          color: MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: MobileColors.darkBorder.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with gradient background
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: data.gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: data.gradientColors.first.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: -4,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(data.icon, color: const Color(0xFF051424), size: 48),
            ),
            const SizedBox(height: 32),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                data.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceGrotesk(
                  color: MobileColors.darkText,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                data.subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  color: MobileColors.darkText2,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
