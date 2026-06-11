import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/utils/app_feedback.dart';
import '../../providers/mobile_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../mobile_shell.dart';
import '../home/premium_dashboard_theme.dart';
import '../home/premium_glass_widgets.dart';

class PremiumLoginScreen extends ConsumerStatefulWidget {
  const PremiumLoginScreen({super.key});

  @override
  ConsumerState<PremiumLoginScreen> createState() => _PremiumLoginScreenState();
}

class _PremiumLoginScreenState extends ConsumerState<PremiumLoginScreen>
    with SingleTickerProviderStateMixin {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  bool _isDemoMode = false;
  late AnimationController _bgAnimController;

  @override
  void initState() {
    super.initState();
    _bgAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _bgAnimController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final l10n = AppLocalizations.of(context);
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = 'Please enter username and password');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_isDemoMode) {
        // Demo mode - simulate login
        await Future.delayed(const Duration(seconds: 1));

        // Create a demo user
        final demoUser = MobileUser(
          id: 'demo-user-id',
          username: username,
          fullName: 'Demo User',
          email: 'demo@example.com',
          role: 'trainer',
          phone: '+1234567890',
          avatarUrl: null,
          branch: 'Main Branch',
          raw: {
            'id': 'demo-user-id',
            'username': username,
            'full_name': 'Demo User',
            'email': 'demo@example.com',
            'mobile_role': 'trainer',
            'is_active': true,
          },
        );

        ref.read(mobileAuthProvider.notifier).state = demoUser;

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MobileMainShell()),
          );
        }
      } else {
        // Real Supabase login
        await ref.read(mobileAuthProvider.notifier).login(username, password);

        if (ref.read(mobileAuthProvider) == null) {
          setState(() => _error = 'Invalid credentials or account not active');
        } else if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MobileMainShell()),
          );
        }
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      setState(() => _error = message);
      if (mounted) AppFeedback.error(context, message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: PremiumDashboardColors.bgGradient,
        ),
        child: Stack(
          children: [
            // Animated background orbs
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _bgAnimController,
                  builder: (context, _) => CustomPaint(
                    painter: _NeonBackgroundPainter(_bgAnimController.value),
                  ),
                ),
              ),
            ),

            // Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      _buildLogo(),
                      const SizedBox(height: 16),

                      // App name
                      Text(
                        'Gym Pro Max',
                        style: GoogleFonts.spaceGrotesk(
                          color: PremiumDashboardColors.textPrimary,
                          fontSize: 42,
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
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Glass login card
                      GlassCard(
                        borderRadius: 32,
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome Back',
                              style: GoogleFonts.spaceGrotesk(
                                color: PremiumDashboardColors.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Sign in to continue your fitness journey',
                              style: GoogleFonts.outfit(
                                color: PremiumDashboardColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Username field
                            _buildTextField(
                              controller: _usernameCtrl,
                              label: 'Username',
                              hint: 'Enter your username',
                              icon: Icons.person_outline,
                            ),
                            const SizedBox(height: 20),

                            // Password field
                            _buildTextField(
                              controller: _passwordCtrl,
                              label: 'Password',
                              hint: 'Enter your password',
                              icon: Icons.lock_outline,
                              obscure: _obscure,
                              onToggleObscure: () {
                                setState(() => _obscure = !_obscure);
                              },
                            ),
                            const SizedBox(height: 24),

                            // Error message
                            if (_error != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.red.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.red.withOpacity(0.8),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _error!,
                                        style: GoogleFonts.outfit(
                                          color: Colors.red.withOpacity(0.9),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            // Demo mode toggle
                            GestureDetector(
                              onTap: () {
                                setState(() => _isDemoMode = !_isDemoMode);
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _isDemoMode
                                            ? PremiumDashboardColors
                                                  .purplePrimary
                                            : PremiumDashboardColors
                                                  .textSecondary,
                                        width: 2,
                                      ),
                                    ),
                                    child: _isDemoMode
                                        ? Padding(
                                            padding: const EdgeInsets.all(3),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: PremiumDashboardColors
                                                    .purplePrimary,
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Demo Mode (No connection required)',
                                    style: GoogleFonts.outfit(
                                      color:
                                          PremiumDashboardColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Login button
                            GestureDetector(
                              onTap: _loading ? null : _login,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                decoration: BoxDecoration(
                                  gradient:
                                      PremiumDashboardColors.purpleNeonGradient,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: PremiumDashboardColors
                                          .purplePrimary
                                          .withOpacity(0.4),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: _loading
                                    ? Center(
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        ),
                                      )
                                    : Text(
                                        'Sign In',
                                        style: GoogleFonts.spaceGrotesk(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Forgot password
                            Center(
                              child: Text(
                                'Forgot Password?',
                                style: GoogleFonts.outfit(
                                  color: PremiumDashboardColors.purplePrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Sign up link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: GoogleFonts.outfit(
                              color: PremiumDashboardColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Sign Up',
                            style: GoogleFonts.outfit(
                              color: PremiumDashboardColors.purplePrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return NeonGlowContainer(
      glowColor: PremiumDashboardColors.purplePrimary,
      blurRadius: 30,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          gradient: PremiumDashboardColors.purpleNeonGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: PremiumDashboardColors.purplePrimary.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 10,
            ),
          ],
        ),
        child: const Icon(
          Icons.fitness_center_rounded,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscure = false,
    VoidCallback? onToggleObscure,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            color: PremiumDashboardColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: PremiumDashboardColors.glassOverlayLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: PremiumDashboardColors.glassOverlayMedium,
              width: 1,
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            style: GoogleFonts.outfit(
              color: PremiumDashboardColors.textPrimary,
              fontSize: 16,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.outfit(
                color: PremiumDashboardColors.textSecondary,
                fontSize: 14,
              ),
              prefixIcon: Icon(
                icon,
                color: PremiumDashboardColors.textSecondary,
                size: 20,
              ),
              suffixIcon: onToggleObscure != null
                  ? GestureDetector(
                      onTap: onToggleObscure,
                      child: Icon(
                        obscure ? Icons.visibility_off : Icons.visibility,
                        color: PremiumDashboardColors.textSecondary,
                        size: 20,
                      ),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NeonBackgroundPainter extends CustomPainter {
  final double animationValue;

  _NeonBackgroundPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = PremiumDashboardColors.purplePrimary.withOpacity(0.1)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

    final paint2 = Paint()
      ..color = PremiumDashboardColors.tealPrimary.withOpacity(0.08)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

    final paint3 = Paint()
      ..color = PremiumDashboardColors.orangeAccent.withOpacity(0.05)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);

    // Animated orbs
    final center1 = Offset(
      size.width * 0.2 + sin(animationValue * 2 * pi) * 50,
      size.height * 0.3 + cos(animationValue * 2 * pi) * 30,
    );
    canvas.drawCircle(center1, 150, paint1);

    final center2 = Offset(
      size.width * 0.8 + sin(animationValue * 2 * pi + pi) * 40,
      size.height * 0.7 + cos(animationValue * 2 * pi + pi) * 50,
    );
    canvas.drawCircle(center2, 120, paint2);

    final center3 = Offset(
      size.width * 0.5 + sin(animationValue * 2 * pi + pi / 2) * 60,
      size.height * 0.5 + cos(animationValue * 2 * pi + pi / 2) * 40,
    );
    canvas.drawCircle(center3, 100, paint3);
  }

  @override
  bool shouldRepaint(_NeonBackgroundPainter oldDelegate) => true;
}
