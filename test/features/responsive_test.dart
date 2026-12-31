// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

const _screens = {
  'small phone': Size(320, 568),
  'small phone, landscape': Size(568, 320),
  'tablet': Size(768, 1024),
  'tablet, landscape': Size(1024, 768),
  'desktop': Size(1920, 1080),
};

const _products = [
  SelectionItem(
    value: 1,
    label: 'Express delivery to an address outside the metropolitan area',
    description: 'Before noon on the next working day, except on holidays',
    leading: Icon(Icons.local_shipping_outlined),
    trailing: Text('1,299.99'),
  ),
  SelectionItem(
    value: 2,
    label: 'Pneumonoultramicroscopicsilicovolcanoconiosis',
    trailing: Text('Free'),
  ),
  SelectionItem(value: 3, label: 'Pickup', enabled: false),
  SelectionItem(value: 4, label: 'Standard'),
  SelectionItem(value: 5, label: 'Economy'),
];

void main() {
  void setScreen(WidgetTester tester, Size size, {double keyboard = 0}) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);
  }

  Widget page({required ListOpenMode mode, required double textScale}) =>
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          appBar: AppBar(title: const Text('Page')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              MultiListSelectionFormField<int>(
                hintText: 'Choose how to receive the order',
                listItems: _products,
                initialValue: [_products[0], _products[1]],
                openMode: mode,
                search: const SelectionSearch(hintText: 'Search a method'),
                selectAll: const SelectAllOption(),
                headerBuilder: (_, state) => Wrap(
                  spacing: 8,
                  children: [
                    for (final item in state.selectedItems)
                      Chip(label: Text(item.label)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListSelectionFormField<int>(
                hintText: 'Choose how to receive the order',
                listItems: _products,
                initialValue: _products[0],
                openMode: mode,
              ),
              const SizedBox(height: 600),
            ]),
          ),
        ),
      );

  for (final MapEntry(key: name, value: size) in _screens.entries) {
    for (final mode in ListOpenMode.values) {
      for (final textScale in [1.0, 2.0, 3.0]) {
        testWidgets('$name, ${mode.name}, text x${textScale.toInt()}',
            (tester) async {
          setScreen(tester, size);
          await tester.pumpWidget(page(mode: mode, textScale: textScale));
          final fields = find.byType(ListSelectionWidget<int>);

          for (var i = 0; i < 2; i++) {
            final field = fields.at(i);
            await tester.ensureVisible(field);
            await tester.pumpAndSettle();
            final top = tester.getTopLeft(field) + const Offset(20, 20);
            await tester.tapAt(top);
            await tester.pumpAndSettle();
            // An overflow or a layout error fails the test here.
            expect(tester.takeException(), isNull);

            if (mode == ListOpenMode.overlay) {
              final panel = find.byType(CompositedTransformFollower);
              final rect = tester.getRect(find
                  .descendant(of: panel, matching: find.byType(DecoratedBox))
                  .first);
              final screen = Offset.zero & size;
              expect(rect.intersect(screen), rect);
              expect(rect.width, tester.getSize(field).width);
              expect(rect.height, greaterThan(40));
            }
            await tester.tapAt(top);
            await tester.pumpAndSettle();
          }
        });
      }
    }
  }

  testWidgets('landscape phone with the on-screen keyboard', (tester) async {
    const size = Size(568, 320);
    setScreen(tester, size);
    await tester.pumpWidget(page(mode: ListOpenMode.overlay, textScale: 1.3));
    await tester.tapAt(
      tester.getTopLeft(find.byType(ListSelectionWidget<int>).first) +
          const Offset(20, 20),
    );
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(EditableText));
    setScreen(tester, size, keyboard: 190);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.testTextInput.hasAnyClients, isTrue);
    await tester.enterText(find.byType(EditableText), 'stan');
    await tester.pumpAndSettle();
    // The panel scrolls as a whole when it is this short.
    await tester.drag(
      find.byType(CompositedTransformFollower),
      const Offset(0, -60),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Standard').hitTestable(), findsOneWidget);
  });
}
