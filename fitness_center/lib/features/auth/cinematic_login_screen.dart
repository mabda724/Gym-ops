import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/config/cinematic_theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/cinematic_lighting.dart';

class CinematicLoginScreen extends ConsumerStatefulWidget {
  const CinematicLoginScreen({super.key});

  @override
  ConsumerState<CinematicLoginScreen> createState() => _CinematicLoginScreenState();
}

class _CinematicLoginScreenState extends ConsumerState<CinematicLoginScreen>
    with TickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final AuthService _authService = authService;
  
  String? _error;
  bool _loading = false;
  bool _obscure = true;

  late AnimationController _entranceController;
  late AnimationController _glowController;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: CinematicMotion.cinematic,
    )..forward();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    _entranceController.dispose();
    _glowController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final u = _usernameController.text.trim();
    final p = _passwordController.text;
    if (u.isEmpty || u.length > 50 || p.isEmpty || p.length > 128) {
      setState(() => _error = 'Please fill in all fields');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final user = await _authService.login(u, p);
      if (user != null) {
        ref.read(currentUserProvider.notifier).state = user;
      } else {
        setState(() { _error = 'Invalid username or password'; _loading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Connection error. Please try again.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);
    final screenW = MediaQuery.of(context).size.width;
    final isCompact = screenW < 900;

    return Scaffold(
      backgroundColor: isDark ? CinematicColors.cinematicBg : CinematicColors.cinematicLightBg,
      body: CinematicLighting(
        primaryColor: CinematicColors.neonCyan,
        secondaryColor: CinematicColors.neonPurple,
        child: isCompact ? _buildCompactLayout(isDark) : _buildSplitLayout(isDark),
      ),
    );
  }

  Widget _buildSplitLayout(bool isDark) {
    return Row(
      children: [
        // Left: Cinematic brand panel
        Expanded(
          flex: 5,
          child: _CinematicBrandPanel(
            glowController: _glowController,
            floatController: _floatController,
            isDark: isDark,
          ),
        ),
        // Right: Cinematic login form
        Expanded(
          flex: 4,
          child: _CinematicLoginFormPanel(
            entranceController: _entranceController,
            isDark: isDark,
            usernameController: _usernameController,
            passwordController: _passwordController,
            usernameFocus: _usernameFocus,
            passwordFocus: _passwordFocus,
            error: _error,
            loading: _loading,
            obscure: _obscure,
            onToggleObscure: () => setState(() => _obscure = !_obscure),
            onLogin: _login,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactLayout(bool isDark) {
    return Stack(
      children: [
        // Background orbs
        Positioned(
          top: -150,
          left: -100,
          child: FloatingOrb(
            color: CinematicColors.neonCyan,
            size: 400,
            duration: const Duration(seconds: 10),
          ),
        ),
        Positioned(
          bottom: -120,
          right: -80,
          child: FloatingOrb(
            color: CinematicColors.neonPurple,
            size: 350,
            duration: const Duration(seconds: 12),
          ),
        ),
        // Form
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: _CinematicLoginCard(
              entranceController: _entranceController,
              isDark: isDark,
              usernameController: _usernameController,
              passwordController: _passwordController,
              usernameFocus: _usernameFocus,
              passwordFocus: _passwordFocus,
              error: _error,
              loading: _loading,
              obscure: _obscure,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              onLogin: _login,
            ),
          ),
        ),
      ],
    );
  }
}

class _CinematicBrandPanel extends StatelessWidget {
  final AnimationController glowController;
  final AnimationController floatController;
  final bool isDark;

  const _CinematicBrandPanel({
    required this.glowController,
    required this.floatController,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: CinematicColors.auroraGradient,
      ),
      child: Stack(
        children: [
          // Dynamic lighting effects
          AnimatedBuilder(
            animation: glowController,
            builder: (context, _) {
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [
                      CinematicColors.neonCyan.withValues(alpha: 0.2 * glowController.value),
                      CinematicColors.neonPurple.withValues(alpha: 0.15 * glowController.value),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
              );
            },
          ),

          // Content
          Center(
            child: AnimatedBuilder(
              animation: floatController,
              builder: (context, _) {
                return Transform.translate(
                  offset: Offset(0, -10 * floatController.value),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Brand icon with neon glow
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: CinematicColors.auroraGradient,
                          boxShadow: CinematicColors.neonGlow(CinematicColors.neonCyan),
                        ),
                        child: const Icon(
                          Icons.fitness_center_rounded,
                          color: Colors.white,
                          size: 56,
                        ),
                      ).animate()
                        .scale(duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase)
                        .fadeIn(duration: CinematicMotion.normal),
                      
                      const SizedBox(height: 48),

                      // App name
                      Text(
                        appName,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                          shadows: [
                            Shadow(
                              color: CinematicColors.neonCyan.withValues(alpha: 0.5),
                              blurRadius: 30,
                            ),
                          ],
                        ),
                      ).animate()
                        .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.fast)
                        .slideY(begin: 0.3, end: 0, duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase),
                      
                      const SizedBox(height: 16),

                      // Tagline
                      Text(
                        'Professional Gym Management',
                        style: GoogleFonts.outfit(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 1,
                        ),
                      ).animate()
                        .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.normal),
                      
                      const SizedBox(height: 48),

                      // Feature pills with glassmorphism
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          _CinematicFeaturePill(icon: Icons.people_rounded, label: 'Members'),
                          _CinematicFeaturePill(icon: Icons.analytics_rounded, label: 'Analytics'),
                          _CinematicFeaturePill(icon: Icons.shield_rounded, label: 'Secure'),
                          _CinematicFeaturePill(icon: Icons.speed_rounded, label: 'Fast'),
                        ],
                      ).animate()
                        .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.slow),
                    ],
                  ),
                );
              },
            ),
          ),

          // Bottom version badge
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Center(
              child: GlassmorphismContainer(
                opacity: 0.1,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Text(
                  'v$appVersion  •  $currencyCode ($currencySymbol)',
                  style: GoogleFonts.outfit(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CinematicFeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CinematicFeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassmorphismContainer(
      opacity: 0.15,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: CinematicColors.neonCyan),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CinematicLoginFormPanel extends StatelessWidget {
  final AnimationController entranceController;
  final bool isDark;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final FocusNode usernameFocus;
  final FocusNode passwordFocus;
  final String? error;
  final bool loading;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onLogin;

  const _CinematicLoginFormPanel({
    required this.entranceController,
    required this.isDark,
    required this.usernameController,
    required this.passwordController,
    required this.usernameFocus,
    required this.passwordFocus,
    required this.error,
    required this.loading,
    required this.obscure,
    required this.onToggleObscure,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(64),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Text(
                  'Welcome Back',
                  style: GoogleFonts.outfit(
                    color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ).animate(controller: entranceController)
                  .fadeIn(duration: CinematicMotion.normal)
                  .slideX(begin: 0.2, end: 0, duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase),
                
                const SizedBox(height: 12),
                
                Text(
                  'Enter your credentials to access the dashboard',
                  style: GoogleFonts.outfit(
                    color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ).animate(controller: entranceController)
                  .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.fast)
                  .slideX(begin: 0.2, end: 0, duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase),
                
                const SizedBox(height: 48),

                // Username field
                TextField(
                  controller: usernameController,
                  focusNode: usernameFocus,
                  style: GoogleFonts.outfit(
                    color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Username',
                    prefixIcon: const Icon(Icons.person_rounded),
                  ),
                ).animate(controller: entranceController)
                  .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.normal)
                  .slideX(begin: 0.2, end: 0, duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase),
                
                const SizedBox(height: 24),

                // Password field
                TextField(
                  controller: passwordController,
                  focusNode: passwordFocus,
                  obscureText: obscure,
                  style: GoogleFonts.outfit(
                    color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                      onPressed: onToggleObscure,
                    ),
                  ),
                ).animate(controller: entranceController)
                  .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.normal + CinematicMotion.fast)
                  .slideX(begin: 0.2, end: 0, duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase),
                
                const SizedBox(height: 32),

                // Error message
                if (error != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CinematicColors.neonPink.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CinematicColors.neonPink.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_rounded, color: CinematicColors.neonPink, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            error!,
                            style: GoogleFonts.outfit(
                              color: CinematicColors.neonPink,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate()
                    .fadeIn(duration: CinematicMotion.fast)
                    .shake(duration: CinematicMotion.fast, curve: CinematicMotion.bounceEase),

                const SizedBox(height: 32),

                // Login button
                NeonGlowButton(
                  onPressed: onLogin,
                  glowColor: CinematicColors.neonCyan,
                  child: ElevatedButton(
                    onPressed: loading ? null : onLogin,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    child: loading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Sign In',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ).animate(controller: entranceController)
                  .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.slow)
                  .slideX(begin: 0.2, end: 0, duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CinematicLoginCard extends StatelessWidget {
  final AnimationController entranceController;
  final bool isDark;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final FocusNode usernameFocus;
  final FocusNode passwordFocus;
  final String? error;
  final bool loading;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onLogin;

  const _CinematicLoginCard({
    required this.entranceController,
    required this.isDark,
    required this.usernameController,
    required this.passwordController,
    required this.usernameFocus,
    required this.passwordFocus,
    required this.error,
    required this.loading,
    required this.obscure,
    required this.onToggleObscure,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphismContainer(
      opacity: 0.1,
      blur: 30,
      padding: const EdgeInsets.all(48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Logo
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: CinematicColors.auroraGradient,
                  boxShadow: CinematicColors.neonGlow(CinematicColors.neonCyan),
                ),
                child: const Icon(
                  Icons.fitness_center_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ).animate(controller: entranceController)
              .scale(duration: CinematicMotion.cinematic, curve: CinematicMotion.cinematicEase)
              .fadeIn(duration: CinematicMotion.normal),
            
            const SizedBox(height: 32),

            // Title
            Text(
              appName,
              style: GoogleFonts.outfit(
                color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
              textAlign: TextAlign.center,
            ).animate(controller: entranceController)
              .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.fast),
            
            const SizedBox(height: 8),

            Text(
              'Professional Gym Management',
              style: GoogleFonts.outfit(
                color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ).animate(controller: entranceController)
              .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.normal),
            
            const SizedBox(height: 48),

            // Username field
            TextField(
              controller: usernameController,
              focusNode: usernameFocus,
              style: GoogleFonts.outfit(
                color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                labelText: 'Username',
                prefixIcon: const Icon(Icons.person_rounded),
              ),
            ).animate(controller: entranceController)
              .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.normal + CinematicMotion.fast),
            
            const SizedBox(height: 24),

            // Password field
            TextField(
              controller: passwordController,
              focusNode: passwordFocus,
              obscureText: obscure,
              style: GoogleFonts.outfit(
                color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_rounded),
                suffixIcon: IconButton(
                  icon: Icon(obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                  onPressed: onToggleObscure,
                ),
              ),
            ).animate(controller: entranceController)
              .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.normal + CinematicMotion.normal),
            
            const SizedBox(height: 32),

            // Error message
            if (error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CinematicColors.neonPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CinematicColors.neonPink.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_rounded, color: CinematicColors.neonPink, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        error!,
                        style: GoogleFonts.outfit(
                          color: CinematicColors.neonPink,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate()
                .fadeIn(duration: CinematicMotion.fast)
                .shake(duration: CinematicMotion.fast, curve: CinematicMotion.bounceEase),

            const SizedBox(height: 32),

            // Login button
            NeonGlowButton(
              onPressed: onLogin,
              glowColor: CinematicColors.neonCyan,
              child: ElevatedButton(
                onPressed: loading ? null : onLogin,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: loading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Sign In',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ).animate(controller: entranceController)
              .fadeIn(duration: CinematicMotion.normal, delay: CinematicMotion.slow),
          ],
        ),
      ),
    );
  }
}
