import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/auth/login_screen.dart';
import 'package:fitness_center/core/providers.dart';
import 'package:fitness_center/core/config/constants.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('LoginScreen', () {
    testWidgets('renders login form', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('shows Welcome back text', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Welcome back'), findsWidgets);
    });

    testWidgets('shows Sign In button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('shows username field', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('USERNAME'), findsWidgets);
    });

    testWidgets('shows password field', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('PASSWORD'), findsWidgets);
    });

    testWidgets('shows SECURED ACCESS text', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('SECURED ACCESS'), findsOneWidget);
    });

    testWidgets('shows app name in brand panel', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(appName), findsOneWidget);
    });

    testWidgets('shows tagline', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Professional Gym Management'), findsOneWidget);
    });

    testWidgets('can type in username field', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      final usernameField = find.byType(TextField).first;
      await tester.enterText(usernameField, 'admin');
      await tester.pump();
      expect(find.text('admin'), findsOneWidget);
    });

    testWidgets('shows error for empty fields', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      expect(find.text('Please fill in all fields'), findsOneWidget);
    });

    testWidgets('shows theme toggle', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const LoginScreen()));
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.byType(IconButton), findsWidgets);
    });
  });
}
