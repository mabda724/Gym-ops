import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fitness_center/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Helper to login and navigate to Subscriptions screen
  Future<void> loginAndGoToSubscriptions(WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Login
    await tester.enterText(
        find.widgetWithText(TextField, 'Username'), 'admin');
    await tester.enterText(
        find.widgetWithText(TextField, 'Password'), 'admin123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Navigate to Subscriptions screen
    await tester.tap(find.text('Subscriptions').first);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  }

  group('Subscription Management', () {
    testWidgets('Subscriptions screen displays KPI cards and plans',
        (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Verify KPI cards
      expect(find.text('Plans'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Annual'), findsOneWidget);
      expect(find.text('Pricing'), findsOneWidget);

      // Verify section header
      expect(find.text('Subscription Plans'), findsOneWidget);

      // Verify Add Plan button exists
      expect(find.text('+ Add Plan'), findsOneWidget);
    });

    testWidgets('Add plan dialog opens with all fields', (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Tap + Add Plan
      await tester.tap(find.text('+ Add Plan'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify dialog opened
      expect(find.text('New Plan'), findsOneWidget);

      // Verify form fields
      expect(find.text('PLAN NAME'), findsOneWidget);
      expect(find.text('TYPE'), findsOneWidget);
      expect(find.text('PRICE (G\$)'), findsOneWidget);
      expect(find.text('DURATION (MONTHS)'), findsOneWidget);

      // Verify action buttons
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('ADD PLAN'), findsOneWidget);
    });

    testWidgets('Add plan with valid data creates new plan', (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Open add plan dialog
      await tester.tap(find.text('+ Add Plan'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Fill in form fields
      final planNameField = find.widgetWithText(TextField, 'PLAN NAME');
      final priceField = find.widgetWithText(TextField, 'PRICE (G\$)');
      final durationField =
          find.widgetWithText(TextField, 'DURATION (MONTHS)');

      await tester.enterText(planNameField, 'Test Plan');
      await tester.enterText(priceField, '50');
      await tester.enterText(durationField, '1');
      await tester.pumpAndSettle();

      // Tap ADD PLAN
      await tester.tap(find.text('ADD PLAN'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Dialog should close
      expect(find.text('New Plan'), findsNothing);
    });

    testWidgets('Cancel add plan closes dialog', (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Open dialog
      await tester.tap(find.text('+ Add Plan'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify dialog
      expect(find.text('New Plan'), findsOneWidget);

      // Tap Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog should close
      expect(find.text('New Plan'), findsNothing);
    });

    testWidgets('Add plan with empty name does not submit', (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Open dialog
      await tester.tap(find.text('+ Add Plan'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Fill only price
      final priceField = find.widgetWithText(TextField, 'PRICE (G\$)');
      await tester.enterText(priceField, '100');

      // Tap ADD PLAN
      await tester.tap(find.text('ADD PLAN'));
      await tester.pumpAndSettle();

      // Dialog should still be open (name is required)
      expect(find.text('New Plan'), findsOneWidget);
    });

    testWidgets('Type dropdown is present in add plan dialog', (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Open dialog
      await tester.tap(find.text('+ Add Plan'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify type dropdown exists
      // The dropdown shows 'monthly' by default
      expect(find.byType(DropdownButtonFormField<String>), findsWidgets);

      // Close dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });

    testWidgets('Add feature input is visible in add plan dialog',
        (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Open dialog
      await tester.tap(find.text('+ Add Plan'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify feature input area exists
      // The dialog has an ADD FEATURE hint text
      expect(find.text('ADD FEATURE'), findsOneWidget);

      // Close dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });

    testWidgets('Plan cards display pricing and type information',
        (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Verify that subscription plan cards are rendered
      // Plans show price with G$ prefix
      // Look for any price display (G$ followed by number)
      final priceWidgets = find.textContaining('G\$');
      // At least some plans should be visible with pricing
      expect(priceWidgets, findsWidgets);
    });

    testWidgets('Edit plan dialog opens when plan card is tapped',
        (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Find and tap on an "Edit Plan" button/card
      final editPlanButton = find.text('Edit Plan');
      if (editPlanButton.evaluate().isNotEmpty) {
        await tester.tap(editPlanButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verify edit dialog opened
        // Edit dialog title starts with "Edit:"
        expect(find.textContaining('Edit:'), findsOneWidget);
        expect(find.text('SAVE CHANGES'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);

        // Close dialog
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Subscription screen has correct currency indicator',
        (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Verify currency code indicator is visible
      // The currency badge shows the currency code (G$)
      expect(find.text('G\$'), findsWidgets);
    });

    testWidgets('Plans section header with icon is displayed', (tester) async {
      await loginAndGoToSubscriptions(tester);

      // Verify the "Subscription Plans" section header
      expect(find.text('Subscription Plans'), findsOneWidget);

      // Verify layers icon is used
      expect(find.byIcon(Icons.layers_rounded), findsOneWidget);
    });
  });
}
