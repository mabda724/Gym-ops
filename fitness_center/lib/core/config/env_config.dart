import 'package:flutter/foundation.dart';

class EnvConfig {
  static const String _supabaseUrlKey = 'SUPABASE_URL';
  static const String _supabaseAnonKeyKey = 'SUPABASE_ANON_KEY';

  static String get supabaseUrl {
    const url = String.fromEnvironment(_supabaseUrlKey, defaultValue: '');
    return url;
  }

  static String get supabaseAnonKey {
    const key = String.fromEnvironment(_supabaseAnonKeyKey, defaultValue: '');
    return key;
  }

  static bool get isProduction => kReleaseMode;
  static bool get isDevelopment => kDebugMode;
  static bool get isTesting => !kIsWeb && const bool.fromEnvironment('dart.vm.product') == false;
}
