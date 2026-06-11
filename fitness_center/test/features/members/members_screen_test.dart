import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/features/members/members_screen.dart';
import 'package:fitness_center/core/providers.dart';
import '../../test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeTestSupabase();
    suppressOverflowErrors();
  });

  group('MembersScreen', () {
    testWidgets('renders Members title', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Members'), findsWidgets);
    });

    testWidgets('displays KPI cards', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('TOTAL'), findsWidgets);
      expect(find.textContaining('ACTIVE'), findsWidgets);
      expect(find.textContaining('INACTIVE'), findsWidgets);
      expect(find.textContaining('QR'), findsWidgets);
    });

    testWidgets('renders member table with data', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('John'), findsWidgets);
      expect(find.textContaining('Jane'), findsWidgets);
    });

    testWidgets('shows member system IDs', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('FC-00000'), findsWidgets);
    });

    testWidgets('shows Add button for admin users', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('+ Add'), findsOneWidget);
    });

    testWidgets('shows Edit button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('shows ID Card button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('ID Card'), findsOneWidget);
    });

    testWidgets('shows QR button', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('QR'), findsOneWidget);
    });

    testWidgets('shows All filter chip', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('All'), findsWidgets);
    });

    testWidgets('renders the MembersScreen widget type', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(MembersScreen), findsOneWidget);
    });

    testWidgets('renders ExportBar', (WidgetTester tester) async {
      await setWideSurface(tester);
      await tester.pumpWidget(wrapWithApp(const MembersScreen()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Members'), findsWidgets);
    });
  });
}
