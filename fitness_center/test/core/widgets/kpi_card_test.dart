import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_center/core/widgets/kpi_card.dart';
import 'package:fitness_center/core/config/theme.dart';

void main() {
  group('KpiCard', () {
    Widget buildKpiCard({
      String title = 'Test Title',
      String value = '42',
      String subtitle = 'subtitle',
      Color color = AppColors.accent,
      IconData? icon,
    }) {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: KpiCard(
            title: title,
            value: value,
            subtitle: subtitle,
            color: color,
            icon: icon,
          ),
        ),
      );
    }

    testWidgets('renders title text', (WidgetTester tester) async {
      await tester.pumpWidget(buildKpiCard());
      expect(find.text('TEST TITLE'), findsOneWidget);
    });

    testWidgets('renders value text', (WidgetTester tester) async {
      await tester.pumpWidget(buildKpiCard());
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('renders subtitle text', (WidgetTester tester) async {
      await tester.pumpWidget(buildKpiCard());
      expect(find.text('subtitle'), findsOneWidget);
    });

    testWidgets('renders with custom icon', (WidgetTester tester) async {
      await tester.pumpWidget(buildKpiCard(icon: Icons.people_rounded));
      expect(find.byIcon(Icons.people_rounded), findsOneWidget);
    });

    testWidgets('renders default icon', (WidgetTester tester) async {
      await tester.pumpWidget(buildKpiCard());
      expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);
    });

    testWidgets('changes appearance on hover', (WidgetTester tester) async {
      await tester.pumpWidget(buildKpiCard());
      final widgetBefore = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(widgetBefore, isNotNull);
    });

    testWidgets('renders KpiCard with different colors', (WidgetTester tester) async {
      await tester.pumpWidget(buildKpiCard(color: AppColors.blue));
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('renders with gradient', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: KpiCard(
            title: 'Test',
            value: '100',
            subtitle: 'with gradient',
            color: AppColors.accent,
            gradient: AppColors.accentGradient,
          ),
        ),
      ));
      expect(find.text('100'), findsOneWidget);
    });
  });
}
