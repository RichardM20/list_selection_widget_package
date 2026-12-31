import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

import 'helpers.dart';

void main() {
  testWidgets('opens, closes, clears and notifies', (tester) async {
    final controller = ListSelectionController<int>();
    addTearDown(controller.dispose);
    var notifications = 0;
    controller.addListener(() => notifications++);
    List<int>? selected;
    await tester.pumpWidget(app(ListSelectionWidget<int>.multi(
      hintText: 'Pick',
      listItems: options,
      multiSelectValues: [options.first],
      onMultiItemsSelected: (items) => selected = valuesOf(items),
      controller: controller,
    )));

    controller.open();
    await tester.pumpAndSettle();
    expect(find.text('Banana').hitTestable(), findsOneWidget);
    controller.open();
    expect(notifications, 1);

    expect(valuesOf(controller.selectedItems), [1]);
    controller.clear();
    await tester.pump();
    expect(selected, isEmpty);
    expect(find.text('Pick'), findsOneWidget);

    controller.toggle();
    await tester.pumpAndSettle();
    expect(controller.isExpanded, isFalse);
    expect(notifications, 3);

    await tester.pumpWidget(const SizedBox());
    expect(controller.isAttached, isFalse);
    expect(controller.open, throwsAssertionError);
  });

  testWidgets('can move to another widget', (tester) async {
    final controller = ListSelectionController<int>();
    addTearDown(controller.dispose);
    Widget list(String key) => ListSelectionWidget<int>.single(
          key: ValueKey(key),
          hintText: key,
          listItems: options,
          selectedValue: null,
          onSingleItemSelected: (_) {},
          controller: controller,
        );
    await tester.pumpWidget(app(list('a')));
    await tester.pumpWidget(app(list('b')));
    controller.open();
    await tester.pumpAndSettle();
    expect(find.text('Apple').hitTestable(), findsOneWidget);
  });
}
