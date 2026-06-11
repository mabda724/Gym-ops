// ═══════════════════════════════════════════════════════════════
// Mobile Login Screen
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../providers/mobile_providers.dart';
import '../../widgets/mobile_widgets.dart';

class MobileLoginScreen extends ConsumerStatefulWidget {
  const MobileLoginScreen({super.key});

  @override
  ConsumerState<MobileLoginScreen> createState() => _MobileLoginScreenState();
}

class _MobileLoginScreenState extends ConsumerState<MobileLoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _selectedRole = 'trainee';
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_usernameCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() => _error = 'أدخل اسم المستخدم وكلمة المرور');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(mobileAuthProvider.notifier).login(
            _usernameCtrl.text.trim(),
            _passwordCtrl.text,
            role: _selectedRole,
          );
      final user = ref.read(mobileAuthProvider);
      if (user == null) {
        setState(() => _error = 'بيانات الدخول غير صحيحة أو الحساب ليس من نوع $_selectedRole');
      }
    } catch (e) {
      setState(() => _error = 'حدث خطأ أثناء تسجيل الدخول. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: MobileColors.headerGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: MobileColors.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                'Gym Pro Max',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: isDark ? MobileColors.darkText : MobileColors.lightText,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'تطبيق المدرب والمتدرب',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: isDark ? MobileColors.darkText3 : MobileColors.lightText3,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),

              // Role selector
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? MobileColors.darkSurface2 : MobileColors.lightSurface2,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? MobileColors.darkBorder : MobileColors.lightBorder,
                    width: 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _roleBtn(
                        label: 'متدرب',
                        icon: Icons.person_rounded,
                        isSelected: _selectedRole == 'trainee',
                        onTap: () => setState(() => _selectedRole = 'trainee'),
                      ),
                    ),
                    Expanded(
                      child: _roleBtn(
                        label: 'مدرب',
                        icon: Icons.school_rounded,
                        isSelected: _selectedRole == 'trainer',
                        onTap: () => setState(() => _selectedRole = 'trainer'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Username
              TextField(
                controller: _usernameCtrl,
                textInputAction: TextInputAction.next,
                style: GoogleFonts.inter(fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'اسم المستخدم',
                  hintText: 'username',
                  prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),

              // Password
              TextField(
                controller: _passwordCtrl,
                obscureText: _obscure,
                onSubmitted: (_) => _login(),
                style: GoogleFonts.inter(fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'كلمة المرور',
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() => _obscure = !_obscure),
                    child: Icon(
                      _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MobileColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: MobileColors.danger.withValues(alpha: 0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline_rounded, color: MobileColors.danger, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: GoogleFonts.inter(color: MobileColors.danger, fontSize: 12),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
              ],

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('تسجيل الدخول'),
                ),
              ),
              const SizedBox(height: 24),

              // Footer info
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MobileColors.info.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: MobileColors.info.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 18, color: MobileColors.info),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _selectedRole == 'trainee'
                            ? 'كواحد متدرب يمكنك متابعة تمارينك واشتراكاتك وطلب مدرب ليوم واحد عند الحاجة.'
                            : 'كواحد مدرب يمكنك إدارة متدربينك وبرامجهم وخططهم الغذائية ونشر النصائح.',
                        style: GoogleFonts.inter(
                          color: isDark ? MobileColors.darkText2 : MobileColors.lightText2,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Theme toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Consumer(
                    builder: (context, ref, _) {
                      final isDarkTheme = ref.watch(mobileDarkProvider);
                      return GestureDetector(
                        onTap: () => ref.read(mobileDarkProvider.notifier).toggle(),
                        child: Row(
                          children: [
                            Icon(
                              isDarkTheme ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                              size: 18,
                              color: MobileColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isDarkTheme ? 'الوضع الفاتح' : 'الوضع الداكن',
                              style: GoogleFonts.inter(
                                color: MobileColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleBtn({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? MobileColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : MobileColors.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                color: isSelected ? Colors.white : MobileColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
