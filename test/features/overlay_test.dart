// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';
import 'package:list_selection_widget/src/list_selection_widget/overlay/overlay_placement.dart';

import 'helpers.dart';

void main() {
  late List<int> selected;
  late List<bool> expansion;
  setUp(() {
    selected = [];
    expansion = [];
  });

  Widget list({
    int count = 4,
    bool lazy = false,
    bool autoCollapsed = false,
    bool? keyboard,
    bool initiallyExpanded = false,
    SelectionSearch<int>? search,
    Decoration? decoration,
    SelectionItemBuilder<int>? itemBuilder,
    ListSelectionController<int>? controller,
  }) =>
      ListSelectionWidget<int>.single(
        hintText: 'Pick',
        listItems: [
          for (var i = 0; i < count; i++) SelectionItem(value: i, label: 'n$i'),
        ],
        selectedValue: null,
        onSingleItemSelected: (item) => selected.add(item.value),
        onExpansionChanged: expansion.add,
        openMode: ListOpenMode.overlay,
        lazyRows: lazy,
        autoCollapsed: autoCollapsed,
        keyboardNavigation: keyboard,
        initiallyExpanded: initiallyExpanded,
        search: search,
        decoration: decoration,
        itemBuilder: itemBuilder,
        controller: controller,
      );

  const inputs = [
    TextField(key: Key('first')),
    TextField(key: Key('second')),
    TextField(key: Key('third')),
  ];

  Widget page({double before = 0, double after = 0, required Widget child}) =>
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              SizedBox(height: before),
              child,
              ...inputs,
              SizedBox(height: after),
            ],
          ),
        ),
      );

  Finder rows() => find.byType(SingleChildScrollView);
  Offset firstInput(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(const Key('first')));

  testWidgets('opens over the inputs without moving them', (tester) async {
    await tester.pumpWidget(page(child: list()));
    final before = firstInput(tester);
    await tester.tapText('Pick');
    expect(firstInput(tester), before);
    expect(
      tester.getRect(find.text('n0')).overlaps(
            tester.getRect(find.byKey(const Key('first'))),
          ),
      isTrue,
    );

    // The row gets the tap, not the input behind it.
    await tester.tapText('n0');
    expect(selected, [0]);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('a tap outside closes it and reaches the input', (tester) async {
    await tester.pumpWidget(page(
        before: 100,
        after: 900,
        child: list(
          count: 1,
          keyboard: true,
          search: const SelectionSearch(),
        )));
    await tester.tapText('Pick');
    await tester.tapText('Search');
    await tester.tap(find.byKey(const Key('third')));
    await tester.pumpAndSettle();
    expect(expansion, [true, false]);
    final third = tester.state<EditableTextState>(find.descendant(
      of: find.byKey(const Key('third')),
      matching: find.byType(EditableText),
    ));
    expect(third.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('Escape and back close it, and back does not leave the page',
      (tester) async {
    await tester.pumpWidget(page(child: list()));
    await tester.tapText('Pick');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(expansion, [true, false]);
    expect(find.text('n0'), findsNothing);

    await tester.tapText('Pick');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(expansion, [true, false, true, false]);
    expect(find.text('Pick'), findsOneWidget);
  });

  testWidgets('a selection can close the page', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                body: ListSelectionWidget<int>.single(
                  hintText: 'Pick',
                  listItems: options,
                  selectedValue: null,
                  onSingleItemSelected: (_) => Navigator.pop(context),
                  openMode: ListOpenMode.overlay,
                ),
              ),
            ),
          ),
          child: const Text('Go'),
        ),
      ),
    ));
    await tester.tapText('Go');
    await tester.tapText('Pick');
    await tester.tapText('Banana');
    expect(find.text('Go'), findsOneWidget);
    expect(find.text('Pick'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens above when there is no room below', (tester) async {
    await tester.pumpWidget(page(before: 400, child: list(count: 30)));
    await tester.tapText('Pick');
    final field = tester.getRect(find.text('Pick'));
    final panel = tester.getRect(rows());
    expect(panel.bottom, lessThan(field.top));
    expect(panel.top, greaterThanOrEqualTo(0));
    expect(panel.height, lessThanOrEqualTo(320));
  });

  testWidgets('follows the field, and closes when it scrolls away',
      (tester) async {
    await tester.pumpWidget(page(before: 100, after: 2000, child: list()));
    await tester.tapText('Pick');
    double gap() =>
        tester.getTopLeft(find.text('n0')).dy -
        tester.getTopLeft(find.text('Pick')).dy;
    final before = gap();
    await tester.dragFrom(const Offset(400, 550), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(gap(), before);
    expect(expansion, [true]);

    await tester.dragFrom(const Offset(400, 550), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(expansion, [true, false]);
  });

  testWidgets('keeps clear of the on-screen keyboard', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpWidget(page(
      before: 450,
      child: list(count: 30, search: const SelectionSearch()),
    ));
    await tester.tapText('Pick');
    await tester.tapText('Search');
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    expect(expansion, [true]);
    expect(tester.getRect(rows().first).bottom, lessThanOrEqualTo(450));
    expect(tester.getRect(find.byType(EditableText).first).top,
        greaterThanOrEqualTo(0));
    expect(tester.getRect(find.text('Pick')).bottom, lessThanOrEqualTo(450));
  });

  testWidgets('works with the keyboard when it opens above', (tester) async {
    await tester.pumpWidget(page(
      before: 500,
      child: list(keyboard: true, autoCollapsed: true),
    ));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, [1]);
    expect(expansion, [true, false]);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(expansion.last, isTrue);
  });

  testWidgets('Tab goes from the title to the rows', (tester) async {
    await tester.pumpWidget(page(before: 500, child: list(keyboard: true)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, [1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('starts open, and the controller closes it', (tester) async {
    final controller = ListSelectionController<int>();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      page(child: list(initiallyExpanded: true, controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('n0').hitTestable(), findsOneWidget);
    controller.close();
    await tester.pumpAndSettle();
    expect(find.text('n0'), findsNothing);
  });

  testWidgets('a long lazy list works inside a dialog', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: AlertDialog(content: list(count: 10000, lazy: true)),
    ));
    await tester.tapText('Pick');
    await tester.tapText('n2');
    expect(selected, [2]);
    expect(
        find.textContaining(RegExp(r'^n\d')).evaluate().length, lessThan(40));
  });

  testWidgets('Material rows show their ink', (tester) async {
    await tester.pumpWidget(page(
      child: list(
        itemBuilder: (_, item, __) => Material(
          child: InkWell(onTap: () {}, child: Text(item.label)),
        ),
      ),
    ));
    await tester.tapText('Pick');
    await tester.tapText('n0');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a translucent decoration becomes solid', (tester) async {
    await tester.pumpWidget(page(
      child: list(decoration: const BoxDecoration(color: Color(0x22FF0000))),
    ));
    await tester.tapText('Pick');
    final box = tester.widget<Container>(
      find.ancestor(of: rows(), matching: find.byType(Container)).first,
    );
    final decoration = box.decoration! as BoxDecoration;
    expect(decoration.color!.computeLuminance(), greaterThan(0.5));
    expect(decoration.color, isNot(const Color(0x22FF0000)));
    expect(decoration.boxShadow, isNotEmpty);
  });

  testWidgets('works in a form', (tester) async {
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(page(
      child: Form(
        key: form,
        child: ListSelectionFormField<int>(
          hintText: 'Pick',
          listItems: options,
          openMode: ListOpenMode.overlay,
          validator: (item) => item == null ? 'Required' : null,
        ),
      ),
    ));
    expect(form.currentState!.validate(), isFalse);
    await tester.tapText('Pick');
    await tester.tapText('Banana');
    expect(find.text('Apple'), findsNothing);
    expect(form.currentState!.validate(), isTrue);
  });

  group('OverlayPlacement', () {
    const free = Rect.fromLTWH(0, 0, 400, 600);
    test('stays below while there is comfortable room', () {
      final placement = OverlayPlacement.around(
        const Rect.fromLTWH(0, 340, 100, 40),
        free: free,
      );
      expect(placement.isBelow, isTrue);
      expect(placement.maxHeight, 208);
    });

    test('covers the field when there is no room around it', () {
      const free = Rect.fromLTWH(0, 20, 500, 130);
      const field = Rect.fromLTWH(0, 30, 500, 110);
      final placement = OverlayPlacement.around(field, free: free);
      expect(placement.maxHeight, 114);
      // The panel ends at the field's top, moved by the shift and the gap.
      final bottom = field.top + placement.shift - OverlayPlacement.gap;
      expect(bottom, free.bottom - OverlayPlacement.margin);
      expect(placement, OverlayPlacement.around(field, free: free));
      expect(placement.hashCode,
          OverlayPlacement.around(field, free: free).hashCode);
    });

    test('moves up when the field is covered', () {
      final placement = OverlayPlacement.around(
        const Rect.fromLTWH(0, 650, 100, 40),
        free: free,
      );
      expect(placement.isBelow, isFalse);
      expect(placement.shift, -50);
      expect(placement.maxHeight, 588);
    });
  });
}
