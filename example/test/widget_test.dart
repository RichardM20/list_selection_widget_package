// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the checkout form validates', (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.text('Checkout form'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a shipping method'), findsOneWidget);

    await tester.tap(find.text('Shipping method'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Express'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(find.text('Order placed'), findsOneWidget);
  });

  const screens = {
    'small phone': Size(320, 568),
    'small phone, landscape': Size(568, 320),
    'tablet': Size(768, 1024),
    'desktop': Size(1920, 1080),
  };
  for (final MapEntry(key: name, value: size) in screens.entries) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('every page fits: $name, text x${textScale.toInt()}',
          (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(const App());

        for (final label in HomeScreen.labels) {
          await tester.scrollUntilVisible(find.text(label), 200);
          await tester.ensureVisible(find.text(label));
          await tester.pumpAndSettle();
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          // An overflow fails the test.
          expect(tester.takeException(), isNull, reason: label);
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
