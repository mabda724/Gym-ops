import 'package:flutter/foundation.dart';

/// Runtime configuration via --dart-define. Debug builds use safe fallbacks.
class EnvConfig {
  static const String _supabaseUrlKey = 'SUPABASE_URL';
  static const String _supabaseAnonKeyKey = 'SUPABASE_ANON_KEY';

  static const String _debugSupabaseUrl =
      'https://jfxpbbwmhprxwpllcqzg.supabase.co';
  static const String _debugSupabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpmeHBiYndtaHByeHdwbGxjcXpnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAwNDc3MjAsImV4cCI6MjA5NTYyMzcyMH0.M1Ewt9A4MKiQI4BvpUZnNA8VrenfaPMJOkZPjOWtELs';

  static String get supabaseUrl {
    const url = String.fromEnvironment(_supabaseUrlKey);
    if (url.isNotEmpty) return url;
    if (kDebugMode) return _debugSupabaseUrl;
    throw StateError(
      'SUPABASE_URL is required. Pass --dart-define=SUPABASE_URL=... for release builds.',
    );
  }

  static String get supabaseAnonKey {
    const key = String.fromEnvironment(_supabaseAnonKeyKey);
    if (key.isNotEmpty) return key;
    if (kDebugMode) return _debugSupabaseAnonKey;
    throw StateError(
      'SUPABASE_ANON_KEY is required. Pass --dart-define=SUPABASE_ANON_KEY=... for release builds.',
    );
  }

  static bool get isConfigured {
    const url = String.fromEnvironment(_supabaseUrlKey);
    const key = String.fromEnvironment(_supabaseAnonKeyKey);
    return url.isNotEmpty && key.isNotEmpty || kDebugMode;
  }

  static bool get isProduction => kReleaseMode;
  static bool get isDevelopment => kDebugMode;
}
