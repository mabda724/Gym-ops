import 'package:flutter/foundation.dart';

class EnvConfig {
  static const String _supabaseUrlKey = 'SUPABASE_URL';
  static const String _supabaseAnonKeyKey = 'SUPABASE_ANON_KEY';

  static String get supabaseUrl {
    const url = String.fromEnvironment(_supabaseUrlKey);
    if (url.isNotEmpty) return url;
    return 'https://jfxpbbwmhprxwpllcqzg.supabase.co';
  }

  static String get supabaseAnonKey {
    const key = String.fromEnvironment(_supabaseAnonKeyKey);
    if (key.isNotEmpty) return key;
    return 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpmeHBiYndtaHByeHdwbGxjcXpnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAwNDc3MjAsImV4cCI6MjA5NTYyMzcyMH0.M1Ewt9A4MKiQI4BvpUZnNA8VrenfaPMJOkZPjOWtELs';
  }

  static bool get isProduction => kReleaseMode;
  static bool get isDevelopment => kDebugMode;
  static bool get isTesting => kIsWeb ? false : false;
}
