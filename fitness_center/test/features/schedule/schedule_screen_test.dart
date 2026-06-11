import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/schedule/schedule_screen.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('ScheduleScreen', () {
    testWidgets('renders Schedule title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const ScheduleScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Schedule'), findsWidgets);
    });

    testWidgets('shows Add Session button for admin', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const ScheduleScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('+ Add Session'), findsOneWidget);
    });

    testWidgets('renders calendar', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const ScheduleScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(TableCalendar), findsOneWidget);
    });

    testWidgets('renders schedule table', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const ScheduleScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('HIIT Blast'), findsOneWidget);
    });

    testWidgets('shows Edit button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const ScheduleScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('shows Delete button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const ScheduleScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('renders ScheduleScreen widget', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const ScheduleScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(ScheduleScreen), findsOneWidget);
    });
  });
}
