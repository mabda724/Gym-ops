import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/cinematic_theme.dart';

/// Cinematic Lighting Effects
/// 
/// Provides dynamic lighting animations including:
/// - Ambient glow effects
/// - Animated gradient backgrounds
/// - Particle systems
/// - Orb lighting effects
/// - Dynamic shadows

class CinematicLighting extends StatefulWidget {
  final Widget child;
  final bool enableAmbientGlow;
  final bool enableParticles;
  final bool enableOrbLighting;
  final Color? primaryColor;
  final Color? secondaryColor;

  const CinematicLighting({
    super.key,
    required this.child,
    this.enableAmbientGlow = true,
    this.enableParticles = true,
    this.enableOrbLighting = true,
    this.primaryColor,
    this.secondaryColor,
  });

  @override
  State<CinematicLighting> createState() => _CinematicLightingState();
}

class _CinematicLightingState extends State<CinematicLighting>
    with TickerProviderStateMixin {
  late AnimationController _orbController;
  late AnimationController _particleController;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbController.dispose();
    _particleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (widget.enableAmbientGlow) _buildAmbientGlow(),
        if (widget.enableOrbLighting) _buildOrbLighting(),
        if (widget.enableParticles) _buildParticles(),
        widget.child,
      ],
    );
  }

  Widget _buildAmbientGlow() {
    final primaryColor = widget.primaryColor ?? CinematicColors.neonCyan;
    final secondaryColor = widget.secondaryColor ?? CinematicColors.neonPurple;

    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.5,
              colors: [
                primaryColor.withValues(alpha: 0.05 + _glowController.value * 0.05),
                secondaryColor.withValues(alpha: 0.03 + _glowController.value * 0.03),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrbLighting() {
    final primaryColor = widget.primaryColor ?? CinematicColors.neonCyan;
    final secondaryColor = widget.secondaryColor ?? CinematicColors.neonPurple;

    return AnimatedBuilder(
      animation: _orbController,
      builder: (context, child) {
        return Stack(
          children: [
            // Primary orb
            Positioned(
              top: MediaQuery.of(context).size.height * 0.2,
              left: MediaQuery.of(context).size.width * 0.1,
              child: _buildOrb(primaryColor, _orbController.value),
            ),
            // Secondary orb
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.3,
              right: MediaQuery.of(context).size.width * 0.15,
              child: _buildOrb(secondaryColor, (_orbController.value + 0.5) % 1.0),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrb(Color color, double animationValue) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    ).animate(controller: _orbController)
      .scale(
        begin: const Offset(0.8, 0.8),
        end: const Offset(1.2, 1.2),
        duration: const Duration(seconds: 10),
        curve: CinematicMotion.cinematicEase,
      )
      .fadeIn(duration: const Duration(seconds: 2));
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: ParticlePainter(
            animationValue: _particleController.value,
            primaryColor: widget.primaryColor ?? CinematicColors.neonCyan,
            secondaryColor: widget.secondaryColor ?? CinematicColors.neonPurple,
          ),
        );
      },
    );
  }
}

class ParticlePainter extends CustomPainter {
  final double animationValue;
  final Color primaryColor;
  final Color secondaryColor;

  ParticlePainter({
    required this.animationValue,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42); // Consistent seed
    final particleCount = 30;

    for (int i = 0; i < particleCount; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final particleSize = random.nextDouble() * 3 + 1;
      final speed = random.nextDouble() * 0.5 + 0.5;
      final offset = (animationValue * speed + i * 0.1) % 1.0;
      
      final color = i % 2 == 0 ? primaryColor : secondaryColor;
      final paint = Paint()
        ..color = color.withValues(alpha: 0.3 * (1 - offset))
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 2);

      canvas.drawCircle(
        Offset(x, y - offset * size.height * 0.3),
        particleSize,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}

/// Animated Gradient Background
class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;
  final Duration duration;

  const AnimatedGradientBackground({
    super.key,
    required this.child,
    this.colors,
    this.duration = const Duration(seconds: 10),
  });

  @override
  State<AnimatedGradientBackground> createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ??
        [CinematicColors.neonCyan, CinematicColors.neonPurple, CinematicColors.neonPink];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
              stops: [
                0.0,
                0.5 + _controller.value * 0.25,
                1.0,
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Glassmorphism Container
class GlassmorphismContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final BorderRadius? borderRadius;
  final Border? border;
  final EdgeInsets? padding;

  const GlassmorphismContainer({
    super.key,
    required this.child,
    this.blur = 20,
    this.opacity = 0.1,
    this.borderRadius,
    this.border,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        border: border,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: blur,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: child,
        ),
      ),
    );
  }
}

/// Neon Glow Button
class NeonGlowButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Color glowColor;
  final double glowIntensity;

  const NeonGlowButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.glowColor = CinematicColors.neonCyan,
    this.glowIntensity = 0.5,
  });

  @override
  State<NeonGlowButton> createState() => _NeonGlowButtonState();
}

class _NeonGlowButtonState extends State<NeonGlowButton>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onPressed,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: widget.glowColor.withValues(
                    alpha: widget.glowIntensity * _glowController.value * (_isPressed ? 0.5 : 1.0),
                  ),
                  blurRadius: 30,
                  spreadRadius: _isPressed ? 2 : 5,
                ),
              ],
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// Floating Orb Animation
class FloatingOrb extends StatefulWidget {
  final Color color;
  final double size;
  final Duration duration;

  const FloatingOrb({
    super.key,
    this.color = CinematicColors.neonCyan,
    this.size = 100,
    this.duration = const Duration(seconds: 8),
  });

  @override
  State<FloatingOrb> createState() => _FloatingOrbState();
}

class _FloatingOrbState extends State<FloatingOrb>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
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
        return Transform.translate(
          offset: Offset(
            0,
            -20 * _controller.value,
          ),
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  widget.color.withValues(alpha: 0.3),
                  widget.color.withValues(alpha: 0.1),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        );
      },
    );
  }
}
