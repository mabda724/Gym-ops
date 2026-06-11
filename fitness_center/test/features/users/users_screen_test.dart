import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/users/users_screen.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('UsersScreen', () {
    testWidgets('renders Users title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Users'), findsWidgets);
    });

    testWidgets('shows Add User button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('+ Add User'), findsOneWidget);
    });

    testWidgets('shows Edit button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('shows Toggle Active button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Toggle Active'), findsOneWidget);
    });

    testWidgets('displays KPI cards', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('ADMINS'), findsWidgets);
      expect(find.textContaining('OPERATORS'), findsWidgets);
    });

    testWidgets('shows User Directory section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('User Directory'), findsOneWidget);
    });

    testWidgets('displays user data in table', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('admin'), findsWidgets);
      expect(find.text('receptionist'), findsWidgets);
    });

    testWidgets('renders UsersScreen widget', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const UsersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(UsersScreen), findsOneWidget);
    });
  });
}
