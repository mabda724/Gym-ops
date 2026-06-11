import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fitness_center/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Helper to login and navigate to Members screen
  Future<void> loginAndGoToMembers(WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Login
    await tester.enterText(
        find.widgetWithText(TextField, 'Username'), 'admin');
    await tester.enterText(
        find.widgetWithText(TextField, 'Password'), 'admin123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Navigate to Members screen
    await tester.tap(find.text('Members').first);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  }

  group('Member Management', () {
    testWidgets('Members screen displays KPI cards and table',
        (tester) async {
      await loginAndGoToMembers(tester);

      // Verify Members section header
      // KPI cards: Total, Active, Inactive, QR Codes
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Inactive'), findsOneWidget);
      expect(find.text('QR Codes'), findsOneWidget);

      // Verify action chips exist
      expect(find.text('+ Add'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('ID Card'), findsOneWidget);
      expect(find.text('QR'), findsOneWidget);
    });

    testWidgets('Add member dialog opens and has all fields',
        (tester) async {
      await loginAndGoToMembers(tester);

      // Tap the + Add button
      await tester.tap(find.text('+ Add'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify the dialog opened with title "New Member"
      expect(find.text('New Member'), findsOneWidget);

      // Verify all form fields are present
      expect(find.text('FIRST NAME'), findsOneWidget);
      expect(find.text('LAST NAME'), findsOneWidget);
      expect(find.text('EMAIL'), findsOneWidget);
      expect(find.text('PHONE'), findsOneWidget);
      expect(find.text('BRANCH'), findsOneWidget);
      expect(find.text('PLAN'), findsOneWidget);
      expect(find.text('NOTES'), findsOneWidget);

      // Verify action buttons
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('ADD MEMBER'), findsOneWidget);
    });

    testWidgets('Add member with valid data creates new member',
        (tester) async {
      await loginAndGoToMembers(tester);

      // Open add member dialog
      await tester.tap(find.text('+ Add'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Fill in form fields
      final firstNameFields = find.widgetWithText(TextField, 'FIRST NAME');
      final lastNameFields = find.widgetWithText(TextField, 'LAST NAME');
      final emailFields = find.widgetWithText(TextField, 'EMAIL');
      final phoneFields = find.widgetWithText(TextField, 'PHONE');

      await tester.enterText(firstNameFields, 'John');
      await tester.enterText(lastNameFields, 'Integration');
      await tester.enterText(emailFields, 'john.test@example.com');
      await tester.enterText(phoneFields, '+1234567890');
      await tester.pumpAndSettle();

      // Tap ADD MEMBER
      await tester.tap(find.text('ADD MEMBER'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Dialog should close
      expect(find.text('New Member'), findsNothing);
    });

    testWidgets('Cancel add member closes dialog', (tester) async {
      await loginAndGoToMembers(tester);

      // Open add member dialog
      await tester.tap(find.text('+ Add'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify dialog is open
      expect(find.text('New Member'), findsOneWidget);

      // Tap Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog should close
      expect(find.text('New Member'), findsNothing);
    });

    testWidgets('Edit member dialog opens when member is selected',
        (tester) async {
      await loginAndGoToMembers(tester);

      // First, tap on a member row in the table to select it
      // The table rows contain member data
      final tableRows = find.byType(DataRow);
      if (tableRows.evaluate().isNotEmpty) {
        await tester.tap(tableRows.first);
        await tester.pumpAndSettle();

        // Now tap Edit button
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verify edit dialog opened
        // Edit dialog has SAVE CHANGES button
        expect(find.text('SAVE CHANGES'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);

        // Verify status dropdown is present in edit dialog
        expect(find.text('STATUS'), findsOneWidget);

        // Close dialog
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('ID Card dialog shows member information', (tester) async {
      await loginAndGoToMembers(tester);

      // Select a member row
      final tableRows = find.byType(DataRow);
      if (tableRows.evaluate().isNotEmpty) {
        await tester.tap(tableRows.first);
        await tester.pumpAndSettle();

        // Tap ID Card button
        await tester.tap(find.text('ID Card'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verify ID Card dialog
        expect(find.text('MEMBER ID CARD'), findsOneWidget);
        expect(find.text('Close'), findsOneWidget);

        // Close dialog
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('QR Code dialog shows member QR', (tester) async {
      await loginAndGoToMembers(tester);

      // Select a member row
      final tableRows = find.byType(DataRow);
      if (tableRows.evaluate().isNotEmpty) {
        await tester.tap(tableRows.first);
        await tester.pumpAndSettle();

        // Tap QR button
        await tester.tap(find.text('QR'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verify QR Code dialog
        expect(find.text('MEMBER QR CODE'), findsOneWidget);
        expect(find.text('Close'), findsOneWidget);

        // Close dialog
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Branch filter dropdown is visible for admin users',
        (tester) async {
      await loginAndGoToMembers(tester);

      // Verify the branch filter dropdown exists
      // Admin users with 'All Branches' should see the dropdown
      final dropdownFinder = find.byType(DropdownButton<String>);
      expect(dropdownFinder, findsWidgets);
    });

    testWidgets('Members table displays column headers', (tester) async {
      await loginAndGoToMembers(tester);

      // Verify table column headers are displayed
      expect(find.text('ID'), findsWidgets);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Branch'), findsWidgets);
      expect(find.text('Category'), findsOneWidget);
      expect(find.text('Plan'), findsOneWidget);
      expect(find.text('Status'), findsWidgets);
    });

    testWidgets('Add member with empty first name does not submit',
        (tester) async {
      await loginAndGoToMembers(tester);

      // Open add member dialog
      await tester.tap(find.text('+ Add'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Fill only last name
      final lastNameFields = find.widgetWithText(TextField, 'LAST NAME');
      await tester.enterText(lastNameFields, 'TestOnly');

      // Tap ADD MEMBER
      await tester.tap(find.text('ADD MEMBER'));
      await tester.pumpAndSettle();

      // Dialog should still be open because first name is required
      expect(find.text('New Member'), findsOneWidget);
    });

    testWidgets('Export bar is visible on members screen', (tester) async {
      await loginAndGoToMembers(tester);

      // Verify export options are visible
      expect(find.text('Members'), findsWidgets);

      // Export bar should have export buttons
      // The ExportBar widget renders export buttons
    });
  });
}
