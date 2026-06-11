// ═══════════════════════════════════════════════════════════════
// Mobile App Entry Point - Gym Pro Max
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'mobile/config/mobile_theme.dart';
import 'mobile/core/i18n/app_localizations.dart';
import 'mobile/features/auth/premium_login_screen.dart';
import 'mobile/features/auth/premium_splash_screen.dart';
import 'mobile/features/mobile_shell.dart';
import 'mobile/core/widgets/onboarding_screen.dart';
import 'mobile/providers/mobile_providers.dart';

class MobileApp extends ConsumerStatefulWidget {
  const MobileApp({super.key});

  @override
  ConsumerState<MobileApp> createState() => _MobileAppState();
}

class _MobileAppState extends ConsumerState<MobileApp> {
  bool _themeLoaded = false;
  bool _hasSeenOnboarding = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final localeNotifier = ref.read(localeProvider.notifier);
    await localeNotifier.init();

    final notifier = ref.read(mobileDarkProvider.notifier);
    await notifier.init();

    await ref.read(mobileAuthProvider.notifier).tryRestore();

    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    setState(() => _themeLoaded = true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(mobileDarkProvider);
    final user = ref.watch(mobileAuthProvider);
    final locale = ref.watch(localeProvider);

    if (!_themeLoaded) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: MobileTheme.dark(),
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Color(0xFF10B981),
              ),
            ),
          ),
        ),
      );
    }

    final localeCode = locale == AppLocale.es ? 'es' : 'en';

    return MaterialApp(
      title: 'Gym Pro Max',
      debugShowCheckedModeBanner: false,
      locale: Locale(localeCode),
      supportedLocales: const [Locale('en'), Locale('es')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: MobileTheme.light(),
      darkTheme: MobileTheme.dark(),
      home: !_hasSeenOnboarding
          ? OnboardingScreen(
              onComplete: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('has_seen_onboarding', true);
                setState(() => _hasSeenOnboarding = true);
              },
            )
          : user == null
          ? const PremiumSplashScreen()
          : const MobileMainShell(),
    );
  }
}
