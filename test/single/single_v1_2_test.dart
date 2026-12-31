// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

const items = [
  SelectionItem<int?>(value: 1, label: 'Apple'),
  SelectionItem<int?>(value: null, label: 'None'),
];

Widget app({
  SelectionItem<int?>? selected,
  ValueChanged<SelectionItem<int?>>? onSelected,
  ValueChanged<bool>? onExpansionChanged,
  bool initiallyExpanded = true,
  bool autoCollapsed = false,
  bool allowReselect = false,
  double? maxHeight,
  IconStyleData? iconStyle,
}) {
  return MaterialApp(
    home: Center(
      child: ListSelectionWidget<int?>.single(
        hintText: 'Pick one',
        listItems: items,
        selectedValue: selected,
        onSingleItemSelected: onSelected ?? (_) {},
        onExpansionChanged: onExpansionChanged,
        initiallyExpanded: initiallyExpanded,
        autoCollapsed: autoCollapsed,
        allowReselect: allowReselect,
        maxHeight: maxHeight,
        iconStyle: iconStyle,
      ),
    ),
  );
}

void main() {
  testWidgets('allowReselect fires the callback and collapses', (tester) async {
    var selections = 0;
    final expansion = <bool>[];
    await tester.pumpWidget(app(
      selected: items.first,
      onSelected: (_) => selections++,
      onExpansionChanged: expansion.add,
      autoCollapsed: true,
      allowReselect: true,
    ));
    await tester.tap(find.text('Apple').last);
    await tester.pumpAndSettle();
    expect(selections, 1);
    expect(expansion, [false]);
  });

  testWidgets('the gap next to the title icon opens the list', (tester) async {
    final expansion = <bool>[];
    await tester.pumpWidget(app(
      initiallyExpanded: false,
      onExpansionChanged: expansion.add,
    ));
    final icon = tester.getRect(find.byType(AnimatedRotation));
    await tester.tapAt(icon.centerLeft - const Offset(12, 0));
    expect(expansion, [true]);
  });

  testWidgets('an item with a null value can be selected', (tester) async {
    SelectionItem<int?>? selected;
    await tester.pumpWidget(app(onSelected: (item) => selected = item));
    await tester.tap(find.text('None'));
    expect(selected?.label, 'None');
  });

  testWidgets('maxHeight can be smaller than 10% of the screen',
      (tester) async {
    await tester.pumpWidget(app(maxHeight: 30));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(SingleChildScrollView)).height, 30);
  });

  testWidgets('title icon colors match their names', (tester) async {
    await tester.pumpWidget(app(
      initiallyExpanded: false,
      iconStyle: const IconStyleData(
        titleIconCollapsedColor: Colors.red,
        titleIconExpandedColor: Colors.green,
      ),
    ));
    Color? color() => tester
        .widget<Icon>(find.descendant(
          of: find.byType(AnimatedRotation),
          matching: find.byType(Icon),
        ))
        .color;
    expect(color(), Colors.red);
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    expect(color(), Colors.green);
  });

  testWidgets('screen readers get the title and item state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(selected: items.first));
    expect(
      tester.getSemantics(find.text('Apple').first),
      matchesSemantics(
        label: 'Apple',
        isButton: true,
        hasTapAction: true,
        hasExpandedState: true,
        isExpanded: true,
      ),
    );
    handle.dispose();
  });
}
