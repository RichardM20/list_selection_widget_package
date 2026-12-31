// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

import 'helpers.dart';

void main() {
  late List<int> selected;
  setUp(() => selected = []);

  Widget multi({
    int? max,
    SelectAllOption? selectAll,
    SelectionSearch<int>? search,
    List<SelectionItem<int>> initial = const [],
    SelectionItemStateBuilder<int>? itemStateBuilder,
    bool enabled = true,
  }) =>
      app(ListSelectionWidget<int>.multi(
        hintText: 'Pick',
        listItems: options,
        multiSelectValues: initial,
        onMultiItemsSelected: (items) => selected = valuesOf(items),
        initiallyExpanded: true,
        maxSelections: max,
        selectAll: selectAll,
        search: search,
        itemStateBuilder: itemStateBuilder,
        enabled: enabled,
      ));

  testWidgets('a disabled item cannot be selected', (tester) async {
    await tester.pumpWidget(multi());
    await tester.tapText('Cherry');
    expect(selected, isEmpty);
    await tester.tapText('Date');
    expect(selected, [4]);
  });

  testWidgets('a disabled widget does not open or select', (tester) async {
    await tester.pumpWidget(multi(enabled: false));
    await tester.tapText('Apple');
    await tester.tapText('Pick');
    expect(selected, isEmpty);
    expect(find.text('Apple').hitTestable(), findsOneWidget);
  });

  testWidgets('maxSelections blocks new items but allows removing',
      (tester) async {
    final states = <int, SelectionItemState<int>>{};
    await tester.pumpWidget(multi(
      max: 2,
      itemStateBuilder: (_, state) {
        states[state.item.value] = state;
        return Text(state.item.label);
      },
    ));
    await tester.tapText('Apple');
    await tester.tapText('Banana');
    expect(states[4]!.isEnabled, isFalse);
    expect(states[1]!.isEnabled, isTrue);
    await tester.tapText('Date');
    expect(selected, [1, 2]);
    await tester.tapText('Apple');
    await tester.tapText('Date');
    expect(selected, [2, 4]);
  });

  testWidgets('maxSelections can change later', (tester) async {
    await tester.pumpWidget(multi(max: 1));
    await tester.tapText('Banana');
    await tester.pumpWidget(multi(max: 2));
    await tester.tapText('Date');
    expect(selected, [2, 4]);
  });

  testWidgets('select all skips disabled items and then clears',
      (tester) async {
    await tester.pumpWidget(multi(selectAll: const SelectAllOption()));
    await tester.tapText('Select all');
    expect(selected, [1, 2, 4]);
    await tester.tapText('Clear all');
    expect(selected, isEmpty);
  });

  testWidgets('select all stops at the maximum', (tester) async {
    await tester.pumpWidget(multi(selectAll: const SelectAllOption(), max: 2));
    await tester.tapText('Select all');
    expect(selected, [1, 2]);
    await tester.tapText('Clear all');
    expect(selected, isEmpty);
  });

  testWidgets('clear all keeps a selected item that is disabled',
      (tester) async {
    await tester.pumpWidget(multi(
      selectAll: const SelectAllOption(),
      initial: [options[2]],
    ));
    await tester.tapText('Select all');
    await tester.tapText('Clear all');
    expect(selected, [3]);
  });

  testWidgets('select all acts on the items that match the search',
      (tester) async {
    await tester.pumpWidget(multi(
      selectAll: const SelectAllOption(),
      search: const SelectionSearch(),
    ));
    await tester.enterText(find.byType(EditableText), 'an');
    await tester.pump();
    await tester.tapText('Select all');
    expect(selected, [2]);
  });
}
