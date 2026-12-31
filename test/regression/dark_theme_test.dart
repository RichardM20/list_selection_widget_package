// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

const _options = [
  SelectionItem(value: 1, label: 'Apple'),
  SelectionItem(value: 2, label: 'Banana'),
];

Widget _app({
  Brightness brightness = Brightness.dark,
  Color? inheritedColor,
  Decoration? decoration,
  TextStyleData? textStyle,
  SelectionItemBuilder<int>? itemBuilder,
}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Material(
      child: DefaultTextStyle.merge(
        style: TextStyle(color: inheritedColor),
        child: ListSelectionWidget<int>.single(
          hintText: 'Pick one',
          listItems: _options,
          selectedValue: _options.first,
          onSingleItemSelected: (_) {},
          initiallyExpanded: true,
          decoration: decoration,
          textStyle: textStyle,
          itemBuilder: itemBuilder,
        ),
      ),
    ),
  );
}

/// The color that is painted for the title (0) or the selected row (1).
Color? _paintedColor(WidgetTester tester, int index) => tester
    .widget<RichText>(find.descendant(
      of: find.text('Apple').at(index),
      matching: find.byType(RichText),
    ))
    .text
    .style
    ?.color;

void main() {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);

  testWidgets('the selected item is readable in a dark theme', (tester) async {
    await tester.pumpWidget(_app());
    expect(_paintedColor(tester, 1), black);
  });

  testWidgets('styles without a color are readable in a dark theme',
      (tester) async {
    await tester.pumpWidget(_app(
      textStyle: const TextStyleData(
        titleStyle: TextStyle(fontSize: 20),
        selectedItemTextStyle: TextStyle(fontSize: 20),
      ),
    ));
    expect(_paintedColor(tester, 0), black);
    expect(_paintedColor(tester, 1), black);
  });

  testWidgets('a custom decoration keeps the inherited color', (tester) async {
    await tester.pumpWidget(_app(
      inheritedColor: white,
      decoration: const BoxDecoration(color: Color(0xFF222222)),
    ));
    expect(_paintedColor(tester, 1), white);
  });

  testWidgets('a readable inherited color is kept', (tester) async {
    await tester.pumpWidget(_app(inheritedColor: Colors.orange));
    expect(_paintedColor(tester, 1), Colors.orange);
  });

  testWidgets('a color in the style is kept', (tester) async {
    await tester.pumpWidget(_app(
      textStyle: const TextStyleData(
        selectedItemTextStyle: TextStyle(color: white),
      ),
    ));
    expect(_paintedColor(tester, 1), white);
  });

  testWidgets('itemBuilder keeps the inherited color', (tester) async {
    await tester.pumpWidget(_app(
      inheritedColor: white,
      itemBuilder: (_, item, __) => ColoredBox(
        color: black,
        child: Text(item.label),
      ),
    ));
    expect(_paintedColor(tester, 1), white);
  });
}
