import 'package:flutter/foundation.dart';

class EnvConfig {
  static const String _supabaseUrlKey = 'SUPABASE_URL';
  static const String _supabaseAnonKeyKey = 'SUPABASE_ANON_KEY';

  static String get supabaseUrl {
    const url = String.fromEnvironment(_supabaseUrlKey);
    if (url.isEmpty) {
      throw StateError(
        '$_supabaseUrlKey is not configured. '
        'Build with --dart-define=$_supabaseUrlKey=https://<project>.supabase.co',
      );
    }
    return url;
  }

  static String get supabaseAnonKey {
    const key = String.fromEnvironment(_supabaseAnonKeyKey);
    if (key.isEmpty) {
      throw StateError(
        '$_supabaseAnonKeyKey is not configured. '
        'Build with --dart-define=$_supabaseAnonKeyKey=<anon-key>',
      );
    }
    return key;
  }

  static bool get isProduction => kReleaseMode;
  static bool get isDevelopment => kDebugMode;
  static bool get isTesting => kIsWeb ? false : false;
}
