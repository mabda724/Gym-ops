import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/pos/pos_screen.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('POSScreen', () {
    testWidgets('renders Point of Sale title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Point of Sale'), findsWidgets);
    });

    testWidgets('shows Customer & Branch section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Customer & Branch'), findsOneWidget);
    });

    testWidgets('shows Scan Barcode section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Scan Barcode'), findsOneWidget);
    });

    testWidgets('shows Shopping Cart section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Shopping Cart'), findsOneWidget);
    });

    testWidgets('shows cart empty message initially', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Cart is empty'), findsOneWidget);
    });

    testWidgets('shows Products section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Products'), findsOneWidget);
    });

    testWidgets('shows Complete Sale button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Complete Sale'), findsOneWidget);
    });

    testWidgets('shows discount field', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Discount'), findsWidgets);
    });

    testWidgets('renders POSScreen widget', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const POSScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(POSScreen), findsOneWidget);
    });
  });
}
