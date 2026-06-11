import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/config/env_config.dart';

void main() {
  group('EnvConfig', () {
    test('supabaseUrl returns a value', () {
      expect(EnvConfig.supabaseUrl, isNotEmpty);
    });

    test('supabaseAnonKey returns a value', () {
      expect(EnvConfig.supabaseAnonKey, isNotEmpty);
    });

    test('isDevelopment returns true in debug mode', () {
      expect(EnvConfig.isDevelopment, isTrue);
    });

    test('isTesting returns true in test mode', () {
      expect(EnvConfig.isTesting, isTrue);
    });
  });
}
