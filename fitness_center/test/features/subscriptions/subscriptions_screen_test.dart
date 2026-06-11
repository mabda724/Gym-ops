import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/subscriptions/subscriptions_screen.dart';
import 'package:fitness_center/core/providers.dart';
import 'package:fitness_center/core/config/constants.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('SubscriptionsScreen', () {
    testWidgets('renders Subscriptions title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Subscriptions'), findsWidgets);
    });

    testWidgets('shows Add Plan button for admin', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('+ Add Plan'), findsOneWidget);
    });

    testWidgets('displays KPI cards', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('PLANS'), findsWidgets);
      expect(find.textContaining('MONTHLY'), findsWidgets);
      expect(find.textContaining('ANNUAL'), findsWidgets);
    });

    testWidgets('displays subscription plan names', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Premium Monthly'), findsOneWidget);
      expect(find.text('Standard Annual'), findsOneWidget);
    });

    testWidgets('displays plan prices', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('G\$50'), findsOneWidget);
      expect(find.text('G\$500'), findsOneWidget);
    });

    testWidgets('displays currency code', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(currencyCode), findsOneWidget);
    });

    testWidgets('shows Subscription Plans section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Subscription Plans'), findsOneWidget);
    });

    testWidgets('renders SubscriptionsScreen widget', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SubscriptionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(SubscriptionsScreen), findsOneWidget);
    });
  });
}
