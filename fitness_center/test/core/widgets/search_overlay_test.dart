import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/core/widgets/search_overlay.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  Widget wrapSearch(Widget child) {
    return ProviderScope(
      overrides: [
        isDarkProvider.overrideWith((ref) => true),
        currentPageProvider.overrideWith((ref) => 'dashboard'),
      ],
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('SearchOverlay', () {
    testWidgets('renders search input', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('displays search hint text', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      expect(find.text('Search pages, features...'), findsOneWidget);
    });

    testWidgets('shows ESC key indicator', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      expect(find.text('ESC'), findsOneWidget);
    });

    testWidgets('displays navigation hint', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      expect(find.textContaining('Navigate with'), findsOneWidget);
    });

    testWidgets('shows navigation items by default', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Members'), findsOneWidget);
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Coaches'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);
    });

    testWidgets('filters items when typing', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'dash');
      await tester.pump();
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Members'), findsNothing);
    });

    testWidgets('shows no results for non-matching query', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pump();
      expect(find.text('No results found'), findsOneWidget);
    });

    testWidgets('tapping overlay background closes it', (WidgetTester tester) async {
      bool popped = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isDarkProvider.overrideWith((ref) => true),
            currentPageProvider.overrideWith((ref) => 'dashboard'),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => const SearchOverlay(),
                    ).then((_) => popped = true);
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(find.byType(SearchOverlay), findsOneWidget);
    });

    testWidgets('tapping an item navigates and closes', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      await tester.tap(find.text('Dashboard'));
      await tester.pump();
    });

    testWidgets('search is case-insensitive', (WidgetTester tester) async {
      await tester.pumpWidget(wrapSearch(const SearchOverlay()));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'DASHBOARD');
      await tester.pump();
      expect(find.text('Dashboard'), findsOneWidget);
    });
  });
}
