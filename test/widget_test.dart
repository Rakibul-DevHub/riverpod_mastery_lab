import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_mastery_lab/main.dart';

void main() {
  testWidgets('DayFlow single-screen workspace renders and supports inline add', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DayFlowApp());

    // Header & single-screen sections
    expect(find.text('DayFlow'), findsOneWidget);
    expect(find.text('Today · Single-screen workspace'), findsOneWidget);
    expect(find.text('Done'), findsNWidgets(2)); // Stats label + Done filter chip
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);

    // Collapsible Focus Timer
    expect(find.text('00:15'), findsOneWidget);
    expect(find.text('Hide'), findsOneWidget);

    // No floating action button (inline add input instead)
    expect(find.byType(FloatingActionButton), findsNothing);

    // Add a new task inline
    await tester.enterText(find.byType(TextField), 'Practice Riverpod Notifier');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Practice Riverpod Notifier'), findsOneWidget);
  });
}
