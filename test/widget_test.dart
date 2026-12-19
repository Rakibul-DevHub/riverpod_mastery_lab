import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_mastery_lab/main.dart';

void main() {
  testWidgets('DayFlow Riverpod workspace renders and adds tasks inline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DayFlowApp()));
    await tester.pumpAndSettle();

    // 1. App Bar
    expect(find.text('DayFlow'), findsOneWidget);
    expect(find.text('Today · Single-screen workspace'), findsOneWidget);

    // 2. Stats Row
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);

    // 3. Mini Focus Timer Card
    expect(find.text('00:15'), findsOneWidget);
    expect(find.text('Hide'), findsOneWidget);

    // 4. Inline Add Task
    await tester.enterText(find.byType(TextField), 'Master Riverpod Providers');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Master Riverpod Providers'), findsOneWidget);
  });
}
