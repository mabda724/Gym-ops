import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/coaches/coaches_screen.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('CoachesScreen', () {
    testWidgets('renders Coaches title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Coaches'), findsWidgets);
    });

    testWidgets('shows Add Coach button for admin', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('+ Add Coach'), findsOneWidget);
    });

    testWidgets('displays KPI cards', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('AVG RATING'), findsWidgets);
      expect(find.textContaining('CLIENTS'), findsWidgets);
      expect(find.textContaining('AVG CERTS'), findsWidgets);
    });

    testWidgets('displays coach name', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Mike Brown'), findsOneWidget);
    });

    testWidgets('displays coach specialization', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Strength Training'), findsWidgets);
    });

    testWidgets('shows Coach Directory section', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Coach Directory'), findsWidgets);
    });

    testWidgets('shows coach count', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('1 coaches'), findsOneWidget);
    });

    testWidgets('displays star rating', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.star_rounded), findsWidgets);
    });

    testWidgets('renders CoachesScreen widget', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const CoachesScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(CoachesScreen), findsOneWidget);
    });
  });
}
