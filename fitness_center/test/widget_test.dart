import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/config/env_config.dart';

void main() {
  group('EnvConfig', () {
    test('throws StateError when SUPABASE_URL is not configured', () {
      expect(
        () => EnvConfig.supabaseUrl,
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('SUPABASE_URL'),
          ),
        ),
      );
    });

    test('throws StateError when SUPABASE_ANON_KEY is not configured', () {
      expect(
        () => EnvConfig.supabaseAnonKey,
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('SUPABASE_ANON_KEY'),
          ),
        ),
      );
    });
  });
}
