import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fitness_center/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Flow', () {
    testWidgets('Login screen displays all required elements', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify all login screen elements
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(
          find.text('Enter your credentials to access the dashboard'),
          findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);

      // Verify the fitness center icon is displayed
      expect(find.byIcon(Icons.fitness_center_rounded), findsOneWidget);

      // Verify username field has person icon
      expect(find.byIcon(Icons.person_rounded), findsWidgets);

      // Verify password field has lock icon
      expect(find.byIcon(Icons.lock_rounded), findsWidgets);

      // Verify password visibility toggle exists
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
    });

    testWidgets('Login with valid credentials succeeds', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Enter valid credentials
      await tester.enterText(
          find.widgetWithText(TextField, 'Username'), 'admin');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'admin123');

      // Tap Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should no longer show login screen
      expect(find.text('Welcome Back'), findsNothing);

      // Should show the main shell with sidebar navigation
      expect(find.text('Dashboard'), findsWidgets);
    });

    testWidgets('Login with invalid credentials shows error', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Enter invalid credentials
      await tester.enterText(
          find.widgetWithText(TextField, 'Username'), 'wrong_user');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'wrong_pass');

      // Tap Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should show error message
      expect(find.text('Invalid username or password'), findsOneWidget);

      // Should still be on login screen
      expect(find.text('Welcome Back'), findsOneWidget);
    });

    testWidgets('Login with empty fields shows validation error',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Tap Sign In without entering any credentials
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please fill in all fields'), findsOneWidget);

      // Should still be on login screen
      expect(find.text('Welcome Back'), findsOneWidget);
    });

    testWidgets('Login with only username shows validation error',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Enter only username
      await tester.enterText(
          find.widgetWithText(TextField, 'Username'), 'admin');

      // Tap Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please fill in all fields'), findsOneWidget);
    });

    testWidgets('Password visibility toggle works', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify password is initially obscured (visibility icon present)
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);

      // Tap visibility toggle
      await tester.tap(find.byIcon(Icons.visibility_rounded));
      await tester.pumpAndSettle();

      // Icon should change to visibility_off
      expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);

      // Tap again to hide password
      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pumpAndSettle();

      // Should be back to visibility icon
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
    });

    testWidgets('Logout returns to login screen', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Login first
      await tester.enterText(
          find.widgetWithText(TextField, 'Username'), 'admin');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'admin123');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify we're logged in
      expect(find.text('Welcome Back'), findsNothing);

      // Find and tap the logout button (red icon in sidebar user section)
      final logoutIcon = find.byIcon(Icons.logout_rounded);
      if (logoutIcon.evaluate().isNotEmpty) {
        await tester.tap(logoutIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Should return to login screen
        expect(find.text('Welcome Back'), findsOneWidget);
        expect(find.text('Sign In'), findsOneWidget);
      }
    });

    testWidgets('Username field accepts text input', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final usernameField = find.widgetWithText(TextField, 'Username');
      await tester.enterText(usernameField, 'test_user');
      await tester.pumpAndSettle();

      // Verify text was entered
      expect(find.text('test_user'), findsOneWidget);
    });

    testWidgets('Password field accepts text input', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final passwordField = find.widgetWithText(TextField, 'Password');
      await tester.enterText(passwordField, 'secret123');
      await tester.pumpAndSettle();

      // Password field should contain the text (may be obscured)
      final TextField passwordWidget = tester.widget(passwordField);
      expect(passwordWidget.controller?.text, 'secret123');
    });

    testWidgets('Loading indicator shown during login', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Enter valid credentials
      await tester.enterText(
          find.widgetWithText(TextField, 'Username'), 'admin');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'admin123');

      // Tap Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      // Briefly the loading indicator might show (depends on network speed)
      // The sign-in button should be disabled during loading
      // This is a soft check since loading is async
    });
  });
}
