import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qurb/core/widgets/toast.dart';

void main() {
  late Toast toast;

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          toast = Toast.of(context);
          return const Scaffold();
        },
      ),
    ),
  );

  testWidgets('a new message replaces the last one', (tester) async {
    await pumpApp(tester);
    toast.error('one');
    await tester.pumpAndSettle();
    toast.success('two');
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsOneWidget);
  });

  testWidgets('leaves with a tap', (tester) async {
    await pumpApp(tester);
    toast.info('one');
    await tester.pumpAndSettle();
    await tester.tap(find.text('one'));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
  });
}
