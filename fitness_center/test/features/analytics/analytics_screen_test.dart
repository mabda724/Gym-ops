import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/analytics/analytics_screen.dart';
import 'package:fitness_center/core/providers.dart';
import 'package:fitness_center/core/models/models.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('AnalyticsScreen', () {
    testWidgets('renders Analytics title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const AnalyticsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Analytics'), findsWidgets);
    });

    testWidgets('displays KPI cards', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const AnalyticsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('MEMBERS'), findsWidgets);
      expect(find.textContaining('REVENUE'), findsWidgets);
      expect(find.textContaining('TRANSACTIONS'), findsWidgets);
      expect(find.textContaining('AVG SPEND'), findsWidgets);
    });

    testWidgets('shows Member Segments section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const AnalyticsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Member Segments'), findsOneWidget);
    });

    testWidgets('shows Branch Distribution section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const AnalyticsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Branch Distribution'), findsOneWidget);
    });

    testWidgets('shows Training Categories section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const AnalyticsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Training Categories'), findsOneWidget);
    });

    testWidgets('shows access denied for non-authorized users', (WidgetTester tester) async {
      await setWideSurface(tester);
      final trainerUser = AppUser(
        id: 'u3', username: 'trainer', role: 'trainer',
        fullName: 'Test Trainer', branch: 'Downtown HQ', isActive: true,
      );
      await tester.pumpWidget(wrapWithApp(
        const AnalyticsScreen(),
        overrides: [
          currentUserProvider.overrideWith((ref) => trainerUser),
          isDarkProvider.overrideWith((ref) => true),
        ],
      ));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Access Denied'), findsOneWidget);
    });

    testWidgets('renders AnalyticsScreen widget', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const AnalyticsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(AnalyticsScreen), findsOneWidget);
    });
  });
}
