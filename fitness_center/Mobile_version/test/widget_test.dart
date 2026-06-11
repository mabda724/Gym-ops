import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center_mobile/mobile_app.dart';

void main() {
  testWidgets('MobileApp renders loading shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MobileApp()),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
