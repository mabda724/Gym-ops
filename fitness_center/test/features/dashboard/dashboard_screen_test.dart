import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/dashboard/dashboard_screen.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('DashboardScreen', () {
    testWidgets('renders Dashboard title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const DashboardScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Dashboard'), findsWidgets);
    });

    testWidgets('shows LIVE indicator', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const DashboardScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('LIVE'), findsOneWidget);
    });

    testWidgets('renders KPI cards when data loads', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const DashboardScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('ACTIVE MEMBERS'), findsWidgets);
      expect(find.textContaining('COACHES'), findsWidgets);
      expect(find.textContaining('REVENUE'), findsWidgets);
    });

    testWidgets('shows Recent Purchases section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const DashboardScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Recent Purchases'), findsOneWidget);
    });

    testWidgets('displays purchase data in table', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const DashboardScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Protein Shake'), findsOneWidget);
    });

    testWidgets('shows chart sections', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const DashboardScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Revenue Trend'), findsOneWidget);
      expect(find.text('By Branch'), findsOneWidget);
      expect(find.text('Member Status'), findsOneWidget);
      expect(find.text('Top Categories'), findsOneWidget);
    });

    testWidgets('renders the DashboardScreen widget type', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const DashboardScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(DashboardScreen), findsOneWidget);
    });
  });
}
