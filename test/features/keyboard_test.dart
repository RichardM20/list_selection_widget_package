// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

import 'helpers.dart';

void main() {
  int? selected;
  setUp(() => selected = null);

  Widget single({bool? keyboard, bool lazy = false, bool search = false}) =>
      app(Column(children: [
        const TextField(autofocus: true),
        ListSelectionWidget<int>.single(
          hintText: 'Pick',
          listItems: lazy
              ? [
                  for (var i = 0; i < 1000; i++)
                    SelectionItem(value: i, label: 'n$i'),
                ]
              : options,
          selectedValue: null,
          onSingleItemSelected: (item) => selected = item.value,
          autoCollapsed: true,
          keyboardNavigation: keyboard,
          lazyRows: lazy,
          maxHeight: lazy ? 100 : null,
          search: search ? const SelectionSearch() : null,
        ),
        const TextField(key: Key('last')),
      ]));

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('by default Tab skips the widget, as before', (tester) async {
    await tester.pumpWidget(single());
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    final last = tester.state<EditableTextState>(find.descendant(
      of: find.byKey(const Key('last')),
      matching: find.byType(EditableText),
    ));
    expect(last.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('opens, moves over disabled items, selects and closes',
      (tester) async {
    await tester.pumpWidget(single(keyboard: true));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.text('Apple').hitTestable(), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    await press(tester, LogicalKeyboardKey.enter);
    expect(selected, 4);
    expect(find.text('Apple').hitTestable(), findsNothing);
    // The title has the focus again.
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.text('Apple').hitTestable(), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Apple').hitTestable(), findsNothing);
  });

  testWidgets('arrows leave the search field', (tester) async {
    await tester.pumpWidget(single(keyboard: true, search: true));
    await tester.tapText('Pick');
    await tester.tapText('Search');
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(selected, 1);
  });

  testWidgets('arrows scroll a lazy list', (tester) async {
    await tester.pumpWidget(single(keyboard: true, lazy: true));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);
    for (var i = 0; i < 30; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(find.text('n29').hitTestable(), findsOneWidget);
  });

  testWidgets('lazyRows builds few rows', (tester) async {
    await tester.pumpWidget(single(lazy: true));
    await tester.tapText('Pick');
    expect(
        find.textContaining(RegExp(r'^n\d')).evaluate().length, lessThan(40));
  });
}
