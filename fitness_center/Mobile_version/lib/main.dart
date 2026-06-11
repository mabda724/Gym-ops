// ═══════════════════════════════════════════════════════════════
// Gym Pro Max - Mobile Demo Version
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/env_config.dart';
import 'mobile_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (EnvConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: EnvConfig.supabaseUrl,
        anonKey: EnvConfig.supabaseAnonKey,
      );
    } catch (_) {
      // Supabase init failed — auth screens will surface errors to the user.
    }
  }

  runApp(const ProviderScope(child: MobileApp()));
}
