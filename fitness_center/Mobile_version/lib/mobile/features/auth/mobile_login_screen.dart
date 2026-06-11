// ═══════════════════════════════════════════════════════════════
// Mobile Login Screen - Demo Version
// ═══════════════════════════════════════════════════════════════

import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../providers/mobile_providers.dart';
import '../../core/i18n/app_localizations.dart';

class MobileLoginScreen extends ConsumerStatefulWidget {
  const MobileLoginScreen({super.key});
  @override
  ConsumerState<MobileLoginScreen> createState() => _MobileLoginScreenState();
}

class _MobileLoginScreenState extends ConsumerState<MobileLoginScreen>
    with SingleTickerProviderStateMixin {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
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
    _usernameCtrl.clear();
    _passwordCtrl.clear();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _bgAnimController.dispose();
    super.dispose();
  }

  int _loginAttempts = 0;
  DateTime? _lastFailedLogin;

  Future<void> _login() async {
    final l10n = AppLocalizations.of(context);
    if (_usernameCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() => _error = l10n.invalidCredentials);
      return;
    }

    // Rate limiting: exponential backoff after failed attempts
    if (_loginAttempts >= 3 && _lastFailedLogin != null) {
      final cooldown = Duration(seconds: 2 * _loginAttempts);
      final remaining = _lastFailedLogin!.add(cooldown).difference(DateTime.now());
      if (remaining.isNegative == false) {
        setState(() => _error = 'Too many attempts. Please wait ${remaining.inSeconds}s.');
        return;
      }
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(mobileAuthProvider.notifier)
          .login(_usernameCtrl.text.trim(), _passwordCtrl.text);
      if (ref.read(mobileAuthProvider) == null) {
        _loginAttempts++;
        _lastFailedLogin = DateTime.now();
        setState(() => _error = l10n.invalidCredentials);
      } else {
        _loginAttempts = 0;
        _lastFailedLogin = null;
      }
    } catch (e) {
      _loginAttempts++;
      _lastFailedLogin = DateTime.now();
      setState(() => _error = '${l10n.loginError}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF051424),
      body: Stack(
        children: [
          // Hero background image gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x66051424), Color(0xFF051424)],
                ),
              ),
            ),
          ),
// Animated orbs
  Positioned.fill(
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _bgAnimController,
        builder: (context, _) => CustomPaint(
          painter: _LoginBgPainter(_bgAnimController.value),
        ),
      ),
    ),
  ),
// Loading bar at top
  Positioned(
    top: 0,
    left: 0,
    right: 0,
    height: 3,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        return _LoadingBarInternal(screenWidth: screenWidth);
      },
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
                    // Brand
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MobileColors.primary,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: MobileColors.primary.withValues(alpha: 0.2),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Color(0xFF051424),
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.appTitle,
                      style: GoogleFonts.inter(
                        color: MobileColors.primary,
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.appTagline,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText2,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Glass card
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 440),
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF0D1C2D,
                            ).withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: MobileColors.primary.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.fuelYourPerformance,
                                style: GoogleFonts.inter(
                                  color: MobileColors.darkText,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.enterCredentialsMsg,
                                style: GoogleFonts.inter(
                                  color: MobileColors.darkText2,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 28),

                              // Username
                              _buildField(
                                label: l10n.username,
                                hint: l10n.enterUsername,
                                icon: Icons.mail_outline_rounded,
                                controller: _usernameCtrl,
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 20),

                              // Password
                              _buildField(
                                label: l10n.password,
                                hint: l10n.enterPassword,
                                icon: Icons.lock_outline_rounded,
                                controller: _passwordCtrl,
                                obscure: true,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _login(),
                              ),
                              const SizedBox(height: 8),

                              if (_error != null) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: MobileColors.danger.withValues(
                                      alpha: 0.08,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                   child: Row(
                                     children: [
                                       const Icon(
                                         Icons.error_outline,
                                         color: MobileColors.danger,
                                         size: 16,
                                       ),
                                       const SizedBox(width: 8),
                                       Expanded(
                                         child: Text(
                                           _error!,
                                           style: GoogleFonts.inter(
                                             color: MobileColors.danger,
                                             fontSize: 12,
                                           ),
                                         ),
                                       ),
                                     ],
                                   ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Sign In button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _login,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (_loading)
                                        const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF051424),
                                          ),
                                        )
                                      else ...[
                                        Flexible(
                                          child: Text(
                                            l10n.signIn,
                                            style: GoogleFonts.inter(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 18,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Encrypted badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shield_rounded,
                          color: MobileColors.primary,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.encrypted,
                          style: GoogleFonts.inter(
                            color: MobileColors.darkText3,
                            fontSize: 10,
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
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool obscure = false,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: MobileColors.darkText2,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: MobileColors.darkSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: MobileColors.darkBorder.withValues(alpha: 0.3),
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure ? _obscure : false,
            textInputAction: textInputAction,
            onSubmitted: onSubmitted,
            maxLength: obscure ? 128 : 50,
            buildCounter: (context, {required currentLength, required isFocused, required maxLength}) => null,
            style: GoogleFonts.inter(
              color: MobileColors.darkText,
              fontSize: 16,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                color: MobileColors.darkText3,
                fontSize: 14,
              ),
              prefixIcon: Icon(icon, color: MobileColors.darkText3, size: 20),
              suffixIcon: obscure
                  ? GestureDetector(
                      onTap: () => setState(() => _obscure = !_obscure),
                      child: Icon(
                        _obscure
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        color: MobileColors.darkText3,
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

// ─── Background Painter ────────────────────────────────────
class _LoginBgPainter extends CustomPainter {
  final double t;
  _LoginBgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final o1 = Offset(
      size.width * 0.2 + sin(t * 2 * pi) * 30,
      size.height * 0.3 + cos(t * 2 * pi) * 40,
    );
    _drawRadial(canvas, o1, 200, const Color(0x1AD4FF00));
    final o2 = Offset(
      size.width * 0.8 + sin(t * 2 * pi + 1.5) * 25,
      size.height * 0.7 + cos(t * 2 * pi + 1) * 35,
    );
    _drawRadial(canvas, o2, 180, const Color(0x147BD0FF));
    final o3 = Offset(
      size.width * 0.5 + cos(t * 2 * pi + 3) * 20,
      size.height * 0.5 + sin(t * 2 * pi + 2) * 30,
    );
    _drawRadial(canvas, o3, 150, const Color(0x0F8B5CF6));
  }

  void _drawRadial(Canvas canvas, Offset center, double radius, Color color) {
    final gradient = RadialGradient(colors: [color, Colors.transparent]);
    final paint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _LoginBgPainter old) => old.t != t;
}

class _LoadingBarInternal extends StatelessWidget {
  final double screenWidth;
  const _LoadingBarInternal({required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    return _LoadingBar(screenWidth: screenWidth);
  }
}

class _LoadingBar extends StatefulWidget {
  final double screenWidth;
  const _LoadingBar({required this.screenWidth});

  @override
  State<_LoadingBar> createState() => _LoadingBarState();
}

class _LoadingBarState extends State<_LoadingBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = widget.screenWidth;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return FractionallySizedBox(
          widthFactor: 0.33,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: MobileColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
            margin: EdgeInsets.only(
              left: ((_ctrl.value * 3.0 * screenWidth) - screenWidth * 0.33)
                  .clamp(0.0, double.infinity),
            ),
          ),
        );
      },
    );
  }
}
