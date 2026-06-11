import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/sessions/sessions_screen.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('SessionsScreen', () {
    testWidgets('renders Training Sessions title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SessionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Training Sessions'), findsWidgets);
    });

    testWidgets('shows Refresh button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SessionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Refresh'), findsOneWidget);
    });

    testWidgets('shows Active Sessions header', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SessionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Active Sessions'), findsOneWidget);
    });

    testWidgets('shows empty state when no sessions', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SessionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('No sessions found'), findsOneWidget);
    });

    testWidgets('renders SessionsScreen widget', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const SessionsScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(SessionsScreen), findsOneWidget);
    });
  });
}
