// ═══════════════════════════════════════════════════════════════
// Gym Pro Max - Mobile App Entry Point
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/env_config.dart';
import 'config/mobile_theme.dart';
import 'features/auth/mobile_login_screen.dart';
import 'features/mobile_shell.dart';
import 'providers/mobile_providers.dart';

Future<void> runMobileApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );
  } catch (e) {
    // Supabase initialization error - app will handle gracefully
  }

  runApp(const ProviderScope(child: MobileApp()));
}

class MobileApp extends ConsumerStatefulWidget {
  const MobileApp({super.key});

  @override
  ConsumerState<MobileApp> createState() => _MobileAppState();
}

class _MobileAppState extends ConsumerState<MobileApp> {
  bool _themeLoaded = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // load theme
    final notifier = ref.read(mobileDarkProvider.notifier);
    await notifier.init();
    // try restore session
    await ref.read(mobileAuthProvider.notifier).tryRestore();
    setState(() => _themeLoaded = true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(mobileDarkProvider);
    final user = ref.watch(mobileAuthProvider);

    if (!_themeLoaded) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: MobileTheme.dark(),
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 32, height: 32,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: MobileColors.primary),
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Gym Pro Max - Mobile',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: MobileTheme.light(),
      darkTheme: MobileTheme.dark(),
      home: user == null ? const MobileLoginScreen() : const MobileMainShell(),
    );
  }
}
