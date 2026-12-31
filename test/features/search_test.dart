// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

import 'helpers.dart';

void main() {
  Widget single(SelectionSearch<int> search) =>
      app(ListSelectionWidget<int>.single(
        hintText: 'Pick',
        listItems: options,
        selectedValue: null,
        onSingleItemSelected: (_) {},
        search: search,
      ));

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText), text);
    await tester.pump();
  }

  testWidgets('matches the label and the description', (tester) async {
    await tester.pumpWidget(single(const SelectionSearch()));
    await tester.tapText('Pick');
    await type(tester, 'BAN');
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
    await type(tester, 'red');
    expect(find.text('Apple'), findsOneWidget);
    await type(tester, 'xyz');
    expect(find.text('No results'), findsOneWidget);
  });

  testWidgets('a tap focuses the built-in field', (tester) async {
    await tester.pumpWidget(single(const SelectionSearch()));
    await tester.tapText('Pick');
    await tester.tapText('Search');
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('opening again shows every item', (tester) async {
    await tester.pumpWidget(single(const SelectionSearch()));
    await tester.tapText('Pick');
    await type(tester, 'ban');
    await tester.tapText('Pick');
    await tester.tapText('Pick');
    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('uses the custom filter, field and empty content',
      (tester) async {
    await tester.pumpWidget(single(SelectionSearch(
      filter: (item, query) => '${item.value}' == query,
      fieldBuilder: (_, controller) => TextField(controller: controller),
      emptyBuilder: (_) => const Text('Nothing here'),
    )));
    await tester.tapText('Pick');
    await type(tester, '2');
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
    await type(tester, 'ban');
    expect(find.text('Nothing here'), findsOneWidget);
  });
}
