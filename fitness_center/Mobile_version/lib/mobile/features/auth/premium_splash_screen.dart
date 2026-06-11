import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/mobile_providers.dart';
import '../mobile_shell.dart';
import '../home/premium_dashboard_theme.dart';
import '../home/premium_glass_widgets.dart';
import 'premium_login_screen.dart';

class PremiumSplashScreen extends ConsumerStatefulWidget {
  const PremiumSplashScreen({super.key});

  @override
  ConsumerState<PremiumSplashScreen> createState() =>
      _PremiumSplashScreenState();
}

class _PremiumSplashScreenState extends ConsumerState<PremiumSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    // Navigate after animation
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    // Try to restore session
    await ref.read(mobileAuthProvider.notifier).tryRestore();

    if (!mounted) return;

    final user = ref.read(mobileAuthProvider);
    if (user != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MobileMainShell()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PremiumLoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: PremiumDashboardColors.bgGradient,
        ),
        child: Stack(
          children: [
            // Animated background
            Positioned.fill(child: _AnimatedBackground()),

            // Content
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo with pulse
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: child,
                        );
                      },
                      child: NeonGlowContainer(
                        glowColor: PremiumDashboardColors.purplePrimary,
                        blurRadius: 40,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: PremiumDashboardColors.purpleNeonGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: PremiumDashboardColors.purplePrimary
                                    .withOpacity(0.6),
                                blurRadius: 50,
                                spreadRadius: 15,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.fitness_center_rounded,
                            color: Colors.white,
                            size: 60,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // App name
                    Text(
                      'Gym Pro Max',
                      style: GoogleFonts.spaceGrotesk(
                        color: PremiumDashboardColors.textPrimary,
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Tagline
                    Text(
                      'Premium Fitness Experience',
                      style: GoogleFonts.outfit(
                        color: PremiumDashboardColors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 3,
                      ),
                    ),

                    const SizedBox(height: 64),

                    // Loading indicator
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          PremiumDashboardColors.purplePrimary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Loading text
                    Text(
                      'Loading your fitness journey...',
                      style: GoogleFonts.outfit(
                        color: PremiumDashboardColors.textSecondary,
                        fontSize: 14,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom version info
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Version 1.0.0',
                  style: GoogleFonts.outfit(
                    color: PremiumDashboardColors.textSecondary.withOpacity(
                      0.5,
                    ),
                    fontSize: 12,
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

class _AnimatedBackground extends StatefulWidget {
  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _SplashBackgroundPainter(_controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  final double animationValue;

  _SplashBackgroundPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = PremiumDashboardColors.purplePrimary.withOpacity(0.15)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);

    final paint2 = Paint()
      ..color = PremiumDashboardColors.tealPrimary.withOpacity(0.1)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

    final paint3 = Paint()
      ..color = PremiumDashboardColors.orangeAccent.withOpacity(0.08)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

    // Floating orbs
    final center1 = Offset(
      size.width * 0.15 + sin(animationValue * 2 * pi) * 80,
      size.height * 0.25 + cos(animationValue * 2 * pi) * 50,
    );
    canvas.drawCircle(center1, 200, paint1);

    final center2 = Offset(
      size.width * 0.85 + sin(animationValue * 2 * pi + pi) * 60,
      size.height * 0.75 + cos(animationValue * 2 * pi + pi) * 70,
    );
    canvas.drawCircle(center2, 180, paint2);

    final center3 = Offset(
      size.width * 0.5 + sin(animationValue * 2 * pi + pi / 2) * 70,
      size.height * 0.5 + cos(animationValue * 2 * pi + pi / 2) * 60,
    );
    canvas.drawCircle(center3, 150, paint3);
  }

  @override
  bool shouldRepaint(_SplashBackgroundPainter oldDelegate) => true;
}
