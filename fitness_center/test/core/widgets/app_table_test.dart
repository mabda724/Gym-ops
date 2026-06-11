import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/widgets/app_table.dart';

void main() {
  group('AppTable', () {
    Widget buildTable({
      List<(String, String, double)>? columns,
      List<List<dynamic>>? rows,
      int maxRows = 20,
      ValueChanged<int>? onRowTap,
      int selectedRow = -1,
    }) {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: AppTable(
            columns: columns ?? const [
              ('id', 'ID', 100),
              ('name', 'Name', 150),
              ('status', 'Status', 100),
            ],
            rows: rows ?? const [
              ['1', 'Alice', 'Active'],
              ['2', 'Bob', 'Inactive'],
              ['3', 'Charlie', 'Active'],
            ],
            maxRows: maxRows,
            onRowTap: onRowTap,
            selectedRow: selectedRow,
          ),
        ),
      );
    }

    testWidgets('renders table with column headers', (WidgetTester tester) async {
      await tester.pumpWidget(buildTable());
      expect(find.text('ID'), findsOneWidget);
      expect(find.text('NAME'), findsOneWidget);
      expect(find.text('STATUS'), findsOneWidget);
    });

    testWidgets('renders row data', (WidgetTester tester) async {
      await tester.pumpWidget(buildTable());
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Charlie'), findsOneWidget);
    });

    testWidgets('respects maxRows limit', (WidgetTester tester) async {
      await tester.pumpWidget(buildTable(maxRows: 2));
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      // Charlie should not be displayed (max 2 rows)
      expect(find.text('Charlie'), findsNothing);
    });

    testWidgets('calls onRowTap when row is tapped', (WidgetTester tester) async {
      int? tappedIndex;
      await tester.pumpWidget(buildTable(
        onRowTap: (i) => tappedIndex = i,
      ));
      await tester.tap(find.text('Bob'));
      expect(tappedIndex, equals(1));
    });

    testWidgets('renders with empty rows', (WidgetTester tester) async {
      await tester.pumpWidget(buildTable(rows: []));
      expect(find.text('ID'), findsOneWidget);
      expect(find.byType(DataTable), findsOneWidget);
    });

    testWidgets('renders selected row', (WidgetTester tester) async {
      await tester.pumpWidget(buildTable(selectedRow: 0));
      final dataTable = tester.widget<DataTable>(find.byType(DataTable));
      expect(dataTable.rows[0].selected, isTrue);
    });

    testWidgets('renders single column table', (WidgetTester tester) async {
      await tester.pumpWidget(buildTable(
        columns: const [('val', 'Value', 200)],
        rows: const [
          ['hello'],
          ['world'],
        ],
      ));
      expect(find.text('VALUE'), findsOneWidget);
      expect(find.text('hello'), findsOneWidget);
      expect(find.text('world'), findsOneWidget);
    });
  });
}
