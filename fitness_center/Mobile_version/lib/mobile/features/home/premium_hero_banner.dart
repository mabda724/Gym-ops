import 'dart:ui';
import 'package:flutter/material.dart';
import 'premium_dashboard_theme.dart';
import 'premium_glass_widgets.dart';
import 'premium_dashboard_models.dart';

class PremiumHeroBanner extends StatelessWidget {
  final VoidCallback? onGetStartedTap;

  const PremiumHeroBanner({super.key, this.onGetStartedTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24).copyWith(top: 24),
      child: Container(
        height: 260,
        decoration: BoxDecoration(
          gradient: PremiumDashboardColors.purpleNeonGradient,
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              color: PremiumDashboardColors.purplePrimary.withOpacity(0.4),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: Stack(
            children: [
              // Abstract curved neon lines (using CustomPaint)
              Positioned.fill(child: CustomPaint(painter: NeonLinesPainter())),
              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Premium Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  '🔥',
                                  style: TextStyle(fontSize: 14),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'PREMIUM',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Heading
                          const Text(
                            'Your Fitness\nJourney Starts\nHere',
                            style: PremiumDashboardTextStyles.heroHeading,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 8),
                          // Description
                          Text(
                            'Unlock your full potential with\npersonalized plans',
                            style: PremiumDashboardTextStyles.cardSubtitle
                                .copyWith(fontSize: 12),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 12),
                          // Get Started Button
                          GestureDetector(
                            onTap: onGetStartedTap,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Text(
                                'Get Started',
                                style: PremiumDashboardTextStyles.buttonText
                                    .copyWith(
                                      color:
                                          PremiumDashboardColors.purplePrimary,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Athletic Image Placeholder
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.fitness_center,
                            size: 80,
                            color: Colors.white.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Members Card (floating)
              Positioned(bottom: 16, right: 16, child: _buildMembersCard()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMembersCard() {
    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatars
          SizedBox(
            width: 72,
            height: 32,
            child: Stack(
              children: List.generate(3, (index) {
                return Positioned(
                  left: (index * 20.0),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          PremiumDashboardColors.purplePrimary,
                          PremiumDashboardColors.tealPrimary,
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: PremiumDashboardColors.bgGradientEnd,
                        width: 2,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 50),
          // Text
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '2.4K+',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Active Members',
                style: PremiumDashboardTextStyles.cardSubtitle.copyWith(
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class NeonLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();

    // Draw curved neon lines
    path.moveTo(0, size.height * 0.3);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.1,
      size.width,
      size.height * 0.4,
    );

    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.5,
      size.width,
      size.height * 0.8,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
