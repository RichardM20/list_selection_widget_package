// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

void main() {
  List<SelectionItem<int>> opts() =>
      [for (var i = 1; i < 4; i++) SelectionItem(value: i, label: 'i$i')];
  Widget app(Widget c, {TextDirection d = TextDirection.ltr}) => MaterialApp(
      home: Directionality(
          textDirection: d, child: Material(child: Column(children: [c]))));

  testWidgets('uncontrolled single keeps choice after parent rebuild',
      (t) async {
    late StateSetter set;
    await t.pumpWidget(app(StatefulBuilder(builder: (_, s) {
      set = s;
      return ListSelectionWidget<int>.single(
          hintText: 'h',
          listItems: opts(),
          selectedValue: null,
          onSingleItemSelected: (_) {});
    })));
    await t.tap(find.text('h'));
    await t.pumpAndSettle();
    await t.tap(find.text('i2'));
    await t.pumpAndSettle();
    set(() {});
    await t.pumpAndSettle();
    expect(find.text('i2'), findsNWidgets(2));
  });
  testWidgets('uncontrolled multi keeps choice after parent rebuild',
      (t) async {
    late StateSetter set;
    final o = opts();
    await t.pumpWidget(app(StatefulBuilder(builder: (_, s) {
      set = s;
      return ListSelectionWidget<int>.multi(
          hintText: 'h',
          listItems: o,
          multiSelectValues: List.empty(),
          onMultiItemsSelected: (_) {});
    })));
    await t.tap(find.text('h'));
    await t.pumpAndSettle();
    await t.tap(find.text('i2'));
    await t.pumpAndSettle();
    set(() {});
    await t.pumpAndSettle();
    expect(find.text('i2'), findsNWidgets(2));
  });
  testWidgets('list changed in place is picked up', (t) async {
    late StateSetter set;
    final o = opts();
    final sel = [o[0]];
    await t.pumpWidget(app(StatefulBuilder(builder: (_, s) {
      set = s;
      return ListSelectionWidget<int>.multi(
          hintText: 'h',
          listItems: o,
          multiSelectValues: sel,
          onMultiItemsSelected: (_) {});
    })));
    set(sel.clear);
    await t.pumpAndSettle();
    expect(find.text('h'), findsOneWidget);
  });
  testWidgets('icon gap and rotation follow right-to-left text', (t) async {
    await t.pumpWidget(app(
        ListSelectionWidget<int>.single(
            hintText: 'h',
            listItems: opts(),
            selectedValue: null,
            onSingleItemSelected: (_) {},
            initiallyExpanded: true),
        d: TextDirection.rtl));
    await t.pumpAndSettle();
    final text = t.getRect(find.byType(Text).at(1));
    final icon = t.getRect(find.byType(Icon).at(1));
    expect(icon.left - text.right, greaterThan(10));
    expect(
        t.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns, -0.25);
  });
  testWidgets('closed rows cannot take focus', (t) async {
    final n = FocusNode();
    await t.pumpWidget(app(ListSelectionWidget<int>.single(
        hintText: 'h',
        listItems: opts().take(1).toList(),
        selectedValue: null,
        onSingleItemSelected: (_) {},
        itemBuilder: (_, __, ___) => TextButton(
            focusNode: n, onPressed: () {}, child: const Text('x')))));
    n.requestFocus();
    await t.pump();
    expect(n.hasFocus, isFalse);
  });
}
