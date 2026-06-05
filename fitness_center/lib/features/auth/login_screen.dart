import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  String? _error;
  bool _loading = false;
  bool _obscure = true;
  bool _hoveringLogin = false;

  late AnimationController _entranceController;
  late AnimationController _orbController;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 25000),
    )..repeat();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 15000),
    )..repeat();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    _entranceController.dispose();
    _orbController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final u = _usernameController.text.trim();
    final p = _passwordController.text.trim();
    if (u.isEmpty || p.isEmpty) {
      setState(() => _error = 'Please fill in all fields');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final user = await ref.read(supabaseServiceProvider).auth(u, p);
      if (user != null) {
        ref.read(supabaseServiceProvider).audit(user.id, 'login', '$u logged in');
        ref.read(currentUserProvider.notifier).state = user;
      } else {
        setState(() { _error = 'Invalid username or password'; _loading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Connection error. Please try again.'; _loading = false; });
      debugPrint('Login error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);
    final screenW = MediaQuery.of(context).size.width;
    final isCompact = screenW < 900;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF080A10) : const Color(0xFFF8F9FC),
      body: isCompact ? _buildCompactLayout(isDark) : _buildSplitLayout(isDark),
    );
  }

  // ═══════════════════════════════════════════════════
  // SPLIT LAYOUT — Left immersive panel + Right form
  // ═══════════════════════════════════════════════════
  Widget _buildSplitLayout(bool isDark) {
    return Row(
      children: [
        // Left: immersive brand panel
        Expanded(
          flex: 5,
          child: _BrandPanel(
            orbController: _orbController,
            particleController: _particleController,
            isDark: isDark,
          ),
        ),
        // Right: login form
        Expanded(
          flex: 4,
          child: _LoginFormPanel(
            entranceController: _entranceController,
            isDark: isDark,
            usernameController: _usernameController,
            passwordController: _passwordController,
            usernameFocus: _usernameFocus,
            passwordFocus: _passwordFocus,
            error: _error,
            loading: _loading,
            obscure: _obscure,
            hoveringLogin: _hoveringLogin,
            onToggleObscure: () => setState(() => _obscure = !_obscure),
            onHoverLogin: (v) => setState(() => _hoveringLogin = v),
            onLogin: _login,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════
  // COMPACT LAYOUT — Full-screen stacked
  // ═══════════════════════════════════════════════════
  Widget _buildCompactLayout(bool isDark) {
    return Stack(
      children: [
        // Background orbs
        Positioned(
          top: -120, left: -80,
          child: _AnimatedOrb(
            controller: _orbController,
            color: AppColors.accent,
            size: 350,
            opacity: isDark ? 0.12 : 0.08,
          ),
        ),
        Positioned(
          bottom: -100, right: -60,
          child: _AnimatedOrb(
            controller: _orbController,
            color: AppColors.accent2,
            size: 300,
            opacity: isDark ? 0.08 : 0.05,
          ),
        ),
        // Form
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: _LoginCard(
              entranceController: _entranceController,
              isDark: isDark,
              usernameController: _usernameController,
              passwordController: _passwordController,
              usernameFocus: _usernameFocus,
              passwordFocus: _passwordFocus,
              error: _error,
              loading: _loading,
              obscure: _obscure,
              hoveringLogin: _hoveringLogin,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              onHoverLogin: (v) => setState(() => _hoveringLogin = v),
              onLogin: _login,
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// BRAND PANEL — Full-height left side with immersive visuals
// ═══════════════════════════════════════════════════════════════════
class _BrandPanel extends StatelessWidget {
  final AnimationController orbController;
  final AnimationController particleController;
  final bool isDark;

  const _BrandPanel({
    required this.orbController,
    required this.particleController,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF0A0E15), const Color(0xFF0D1220)]
              : [const Color(0xFFEFF1F5), const Color(0xFFE8ECF4)],
        ),
      ),
      child: Stack(
        children: [
          // Animated orbs
          AnimatedBuilder(
            animation: orbController,
            builder: (context, _) {
              return CustomPaint(
                painter: _OrbPainter(
                  progress: orbController.value,
                  isDark: isDark,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Particles
          AnimatedBuilder(
            animation: particleController,
            builder: (context, _) {
              return CustomPaint(
                painter: _ParticlePainter(
                  progress: particleController.value,
                  isDark: isDark,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Diagonal geometric lines
          CustomPaint(
            painter: _GeometricLinesPainter(isDark: isDark),
            size: Size.infinite,
          ),

          // Content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Brand icon - hexagonal shape
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [AppColors.accent, const Color(0xFF059669)]
                          : [const Color(0xFF059669), const Color(0xFF047857)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        blurRadius: 40,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.fitness_center_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 32),

                // App name
                Text(
                  appName,
                  style: GoogleFonts.spaceGrotesk(
                    color: isDark ? const Color(0xFFF0F2F5) : const Color(0xFF111827),
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),

                // Tagline
                Text(
                  'Professional Gym Management',
                  style: GoogleFonts.inter(
                    color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 24),

                // Feature pills
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _FeaturePill(icon: Icons.people_rounded, label: 'Members', isDark: isDark),
                    _FeaturePill(icon: Icons.analytics_rounded, label: 'Analytics', isDark: isDark),
                    _FeaturePill(icon: Icons.shield_rounded, label: 'Secure', isDark: isDark),
                    _FeaturePill(icon: Icons.speed_rounded, label: 'Fast', isDark: isDark),
                  ],
                ),
              ],
            ),
          ),

          // Bottom version badge
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
                  ),
                ),
                child: Text(
                  'v$appVersion  •  $currencyCode ($currencySymbol)',
                  style: GoogleFonts.inter(
                    color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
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

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _FeaturePill({required this.icon, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.accent.withValues(alpha: 0.8)),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// LOGIN FORM PANEL — Right side
// ═══════════════════════════════════════════════════════════════════
class _LoginFormPanel extends StatelessWidget {
  final AnimationController entranceController;
  final bool isDark;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final FocusNode usernameFocus;
  final FocusNode passwordFocus;
  final String? error;
  final bool loading;
  final bool obscure;
  final bool hoveringLogin;
  final VoidCallback onToggleObscure;
  final ValueChanged<bool> onHoverLogin;
  final VoidCallback onLogin;

  const _LoginFormPanel({
    required this.entranceController,
    required this.isDark,
    required this.usernameController,
    required this.passwordController,
    required this.usernameFocus,
    required this.passwordFocus,
    required this.error,
    required this.loading,
    required this.obscure,
    required this.hoveringLogin,
    required this.onToggleObscure,
    required this.onHoverLogin,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF0C0F16) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : const Color(0xFFE5E7EB);

    return Container(
      color: bg,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
          child: AnimatedBuilder(
            animation: entranceController,
            builder: (context, child) {
              final t = Curves.easeOutCubic.transform(
                entranceController.value.clamp(0.0, 1.0),
              );
              return Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(40 * (1 - t), 0),
                  child: child,
                ),
              );
            },
            child: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome text
                  Text(
                    'Welcome back',
                    style: GoogleFonts.spaceGrotesk(
                      color: isDark ? const Color(0xFFF0F2F5) : const Color(0xFF111827),
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to your account',
                    style: GoogleFonts.inter(
                      color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Username
                  _FormField(
                    label: 'USERNAME',
                    child: TextField(
                      controller: usernameController,
                      focusNode: usernameFocus,
                      onSubmitted: (_) => passwordFocus.requestFocus(),
                      style: GoogleFonts.inter(
                        color: isDark ? const Color(0xFFF0F2F5) : const Color(0xFF111827),
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter username',
                        hintStyle: GoogleFonts.inter(
                          color: isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: isDark ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Password
                  _FormField(
                    label: 'PASSWORD',
                    child: TextField(
                      controller: passwordController,
                      focusNode: passwordFocus,
                      obscureText: obscure,
                      onSubmitted: (_) => onLogin(),
                      style: GoogleFonts.inter(
                        color: isDark ? const Color(0xFFF0F2F5) : const Color(0xFF111827),
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter password',
                        hintStyle: GoogleFonts.inter(
                          color: isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: isDark ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                            size: 18,
                            color: isDark ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
                          ),
                          onPressed: onToggleObscure,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Error
                  if (error != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.red.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: AppColors.red, size: 16),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              error!,
                              style: GoogleFonts.inter(color: AppColors.red, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Login button
                  MouseRegion(
                    onEnter: (_) => onHoverLogin(true),
                    onExit: (_) => onHoverLogin(false),
                    child: GestureDetector(
                      onTap: loading ? null : onLogin,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.accent,
                              AppColors.accentDark,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: hoveringLogin
                              ? [
                                  BoxShadow(
                                    color: AppColors.accent.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: AppColors.accent.withValues(alpha: 0.15),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Sign In',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: borderColor)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'SECURED ACCESS',
                          style: GoogleFonts.inter(
                            color: isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: borderColor)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Theme toggle
                  Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                              size: 14,
                              color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isDark ? 'Light mode' : 'Dark mode',
                              style: GoogleFonts.inter(
                                color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// STANDALONE CARD — For compact/mobile layout
// ═══════════════════════════════════════════════════════════════════
class _LoginCard extends StatelessWidget {
  final AnimationController entranceController;
  final bool isDark;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final FocusNode usernameFocus;
  final FocusNode passwordFocus;
  final String? error;
  final bool loading;
  final bool obscure;
  final bool hoveringLogin;
  final VoidCallback onToggleObscure;
  final ValueChanged<bool> onHoverLogin;
  final VoidCallback onLogin;

  const _LoginCard({
    required this.entranceController,
    required this.isDark,
    required this.usernameController,
    required this.passwordController,
    required this.usernameFocus,
    required this.passwordFocus,
    required this.error,
    required this.loading,
    required this.obscure,
    required this.hoveringLogin,
    required this.onToggleObscure,
    required this.onHoverLogin,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF0F1219) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFE5E7EB);

    return AnimatedBuilder(
      animation: entranceController,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(entranceController.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.06),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.accent, AppColors.accentDark],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 28),
            Text(
              'Welcome back',
              style: GoogleFonts.spaceGrotesk(
                color: isDark ? const Color(0xFFF0F2F5) : const Color(0xFF111827),
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sign in to continue',
              style: GoogleFonts.inter(
                color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 32),
            _FormField(
              label: 'USERNAME',
              child: TextField(
                controller: usernameController,
                focusNode: usernameFocus,
                onSubmitted: (_) => passwordFocus.requestFocus(),
                style: GoogleFonts.inter(
                  color: isDark ? const Color(0xFFF0F2F5) : const Color(0xFF111827),
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter username',
                  hintStyle: GoogleFonts.inter(
                    color: isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _FormField(
              label: 'PASSWORD',
              child: TextField(
                controller: passwordController,
                focusNode: passwordFocus,
                obscureText: obscure,
                onSubmitted: (_) => onLogin(),
                style: GoogleFonts.inter(
                  color: isDark ? const Color(0xFFF0F2F5) : const Color(0xFF111827),
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter password',
                  hintStyle: GoogleFonts.inter(
                    color: isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      size: 18,
                      color: isDark ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
                    ),
                    onPressed: onToggleObscure,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.red, size: 16),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(error!, style: GoogleFonts.inter(color: AppColors.red, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            MouseRegion(
              onEnter: (_) => onHoverLogin(true),
              onExit: (_) => onHoverLogin(false),
              child: GestureDetector(
                onTap: loading ? null : onLogin,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.accent, AppColors.accentDark]),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: hoveringLogin
                        ? [BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))]
                        : [BoxShadow(color: AppColors.accent.withValues(alpha: 0.15), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Center(
                    child: loading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Sign In', style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Secured with AES-256 encryption',
                style: GoogleFonts.inter(
                  color: isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// FORM FIELD
// ═══════════════════════════════════════════════════════════════════
class _FormField extends StatelessWidget {
  final String label;
  final Widget child;

  const _FormField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: isDark ? const Color(0xFF6B7280) : const Color(0xFF6B7280),
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1F2E) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isDark ? const Color(0xFF2A3042) : const Color(0xFFE5E7EB)),
          ),
          child: child,
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// ANIMATED ORB
// ═══════════════════════════════════════════════════════════════════
class _AnimatedOrb extends StatelessWidget {
  final AnimationController controller;
  final Color color;
  final double size;
  final double opacity;

  const _AnimatedOrb({
    required this.controller,
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value * 2 * pi;
        return Transform.translate(
          offset: Offset(sin(t) * 20, cos(t * 0.7) * 15),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: opacity),
                  color.withValues(alpha: opacity * 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// ORB PAINTER
// ═══════════════════════════════════════════════════════════════════
class _OrbPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _OrbPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * pi;

    final orbs = [
      (Offset(size.width * 0.3 + sin(t * 0.5) * 40, size.height * 0.3 + cos(t * 0.3) * 30), 180.0, AppColors.accent),
      (Offset(size.width * 0.7 + cos(t * 0.4) * 35, size.height * 0.7 + sin(t * 0.6) * 25), 150.0, AppColors.accent2),
      (Offset(size.width * 0.5 + sin(t * 0.2) * 20, size.height * 0.5 + cos(t * 0.5) * 20), 120.0, AppColors.purple),
    ];

    for (final (center, radius, color) in orbs) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: isDark ? 0.12 : 0.08),
              color.withValues(alpha: isDark ? 0.04 : 0.02),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) => old.progress != progress;
}

// ═══════════════════════════════════════════════════════════════════
// PARTICLE PAINTER
// ═══════════════════════════════════════════════════════════════════
class _ParticlePainter extends CustomPainter {
  final double progress;
  final bool isDark;
  final Random _rand = Random(77);

  _ParticlePainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final accent = isDark ? AppColors.accent : const Color(0xFF059669);

    for (int i = 0; i < 25; i++) {
      final speed = 0.3 + (i * 0.03) % 0.7;
      final x = ((i * 37) % 100) / 100 * size.width;
      final phase = (i * 1.3) % (2 * pi);
      final t = (progress * speed + phase / (2 * pi)) % 1.0;
      final y = size.height * (1 - t);
      final px = x + sin(t * 2 * pi + phase) * 12;

      double opacity = 0.15 + (i % 5) * 0.08;
      if (t < 0.1) opacity *= t / 0.1;
      if (t > 0.9) opacity *= (1 - t) / 0.1;

      canvas.drawCircle(
        Offset(px, y),
        1 + (i % 3) * 0.5,
        Paint()..color = accent.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => old.progress != progress;
}

// ═══════════════════════════════════════════════════════════════════
// GEOMETRIC LINES
// ═══════════════════════════════════════════════════════════════════
class _GeometricLinesPainter extends CustomPainter {
  final bool isDark;

  _GeometricLinesPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.03)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    // Diagonal lines
    for (double i = -size.height; i < size.width + size.height; i += 80) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricLinesPainter old) => false;
}
