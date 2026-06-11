// ═══════════════════════════════════════════════════════════════
// Gym Pro Max - Main Entry
// Detects platform & dispatches to mobile (Android) or desktop app
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/config/env_config.dart';
import 'core/services/cache_service.dart';
import 'core/services/auth_service.dart';
import 'mobile/mobile_app.dart' as mobile;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check launch mode: ?mode=mobile in dart-define to launch mobile app
  const mode = String.fromEnvironment('mode', defaultValue: 'desktop');

  try {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );

    if (mode != 'mobile') {
      await cacheService.init();
      await authService.initializeSession();
    }
  } catch (e) {
    // Initialization error - app will show loading/error state
  }

  if (mode == 'mobile') {
    runApp(const ProviderScope(child: mobile.MobileApp()));
    return;
  }

  runApp(const ProviderScope(child: FitnessCenterApp()));
}
