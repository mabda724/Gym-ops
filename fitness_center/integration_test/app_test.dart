import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fitness_center/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Launch & Navigation', () {
    testWidgets('App launches and shows login screen', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify login screen elements are present
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('Login with valid credentials navigates to dashboard',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Enter credentials
      final usernameField = find.widgetWithText(TextField, 'Username');
      final passwordField = find.widgetWithText(TextField, 'Password');

      expect(usernameField, findsOneWidget);
      expect(passwordField, findsOneWidget);

      await tester.enterText(usernameField, 'admin');
      await tester.enterText(passwordField, 'admin123');
      await tester.pumpAndSettle();

      // Tap Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should navigate away from login - verify dashboard elements
      expect(find.text('Welcome Back'), findsNothing);
    });

    testWidgets('Navigation between desktop sidebar screens', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Login first
      await tester.enterText(
          find.widgetWithText(TextField, 'Username'), 'admin');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'admin123');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify sidebar navigation items exist
      // The sidebar has items like Dashboard, Members, Subscriptions, etc.
      // Look for the sidebar nav items
      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Members'), findsWidgets);
      expect(find.text('Subscriptions'), findsWidgets);

      // Navigate to Members screen by tapping on Members in sidebar
      final membersNavItem = find.text('Members').first;
      await tester.tap(membersNavItem);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify Members screen header is visible
      // Members screen has KPI cards like Total, Active, Inactive
      expect(find.text('Total'), findsOneWidget);

      // Navigate to Subscriptions
      final subscriptionsNavItem = find.text('Subscriptions').first;
      await tester.tap(subscriptionsNavItem);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify Subscriptions screen loaded
      expect(find.text('Plans'), findsOneWidget);

      // Navigate back to Dashboard
      final dashboardNavItem = find.text('Dashboard').first;
      await tester.tap(dashboardNavItem);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Dashboard should have KPIs
      expect(find.text('Total'), findsOneWidget);
    });

    testWidgets('Theme toggle switches between dark and light mode',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Login
      await tester.enterText(
          find.widgetWithText(TextField, 'Username'), 'admin');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'admin123');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Find and tap the theme toggle button (Light Mode / Dark Mode)
      final themeToggle = find.text('Light Mode');
      if (themeToggle.evaluate().isNotEmpty) {
        await tester.tap(themeToggle);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // After toggle, should show Dark Mode text
        expect(find.text('Dark Mode'), findsOneWidget);
      }
    });
  });
}
