// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

import 'helpers.dart';

void main() {
  Widget multi({
    required List<SelectionItem<int>> items,
    List<SelectionItem<int>> selected = const [],
    void Function(List<SelectionItem<int>>)? onChanged,
    SelectionSearch<int>? search,
    SelectAllOption? selectAll,
    int? max,
    ListOpenMode? mode,
    Duration duration = const Duration(milliseconds: 200),
    bool open = true,
    ListSelectionController<int>? controller,
  }) =>
      ListSelectionWidget<int>.multi(
        hintText: 'Pick',
        listItems: items,
        multiSelectValues: selected,
        onMultiItemsSelected: onChanged ?? (_) {},
        search: search,
        selectAll: selectAll,
        maxSelections: max,
        openMode: mode,
        animationDuration: duration,
        initiallyExpanded: open,
        controller: controller,
      );

  group('duplicate values', () {
    const twins = [
      SelectionItem(value: 1, label: 'One'),
      SelectionItem(value: 1, label: 'Uno'),
      SelectionItem(value: 2, label: 'Two'),
    ];

    testWidgets('multi counts a repeated value once', (tester) async {
      var selected = <SelectionItem<int>>[];
      await tester.pumpWidget(app(StatefulBuilder(
        builder: (_, setState) => multi(
          items: twins,
          selected: selected,
          max: 2,
          onChanged: (items) => setState(() => selected = items),
        ),
      )));
      await tester.tapText('One');
      await tester.tapText('Two');
      expect(valuesOf(selected), [1, 2]);
      expect(find.text('One, Two'), findsOneWidget);
      await tester.tapText('Uno');
      expect(valuesOf(selected), [2]);
    });

    testWidgets('single selects by value', (tester) async {
      final selected = <int>[];
      await tester.pumpWidget(app(ListSelectionWidget<int>.single(
        hintText: 'Pick',
        listItems: twins,
        selectedValue: null,
        onSingleItemSelected: (item) => selected.add(item.value),
        initiallyExpanded: true,
      )));
      await tester.tapText('Uno');
      await tester.tapText('One');
      expect(selected, [1]);
    });
  });

  group('items that change while the list is open', () {
    for (final mode in ListOpenMode.values) {
      testWidgets('${mode.name}: a search follows the new items',
          (tester) async {
        Future<void> pump(List<SelectionItem<int>> items) =>
            tester.pumpWidget(app(multi(
              items: items,
              selected: [options[1]],
              search: const SelectionSearch(),
              mode: mode,
            )));
        await pump(options);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText), 'ba');
        await tester.pumpAndSettle();
        await pump(const [
          SelectionItem(value: 2, label: 'Banana'),
          SelectionItem(value: 9, label: 'Bamboo'),
          SelectionItem(value: 10, label: 'Kiwi'),
        ]);
        await tester.pumpAndSettle();
        expect(find.text('Bamboo'), findsOneWidget);
        expect(find.text('Kiwi'), findsNothing);
        await pump(const []);
        await tester.pumpAndSettle();
        expect(find.text('No results'), findsOneWidget);
        expect(find.text('Pick'), findsOneWidget);
      });
    }

    testWidgets('options that load later pick up the requested selection',
        (tester) async {
      Widget build(List<SelectionItem<int>> items) =>
          app(multi(items: items, selected: [options[1]]));
      await tester.pumpWidget(build(const []));
      expect(find.text('Pick'), findsOneWidget);
      await tester.pumpWidget(build(options));
      expect(find.text('Banana'), findsNWidgets(2));
    });

    testWidgets('the limit can be lower than the current selection',
        (tester) async {
      var selected = <int>[];
      await tester.pumpWidget(app(multi(
        items: options,
        selected: [options[0], options[1]],
        max: 1,
        onChanged: (items) => selected = valuesOf(items),
      )));
      await tester.tapText('Date');
      expect(selected, isEmpty);
      await tester.tapText('Banana');
      expect(selected, [1]);
    });
  });

  group('callbacks that throw', () {
    testWidgets('a filter: it is reported and the field keeps working',
        (tester) async {
      await tester.pumpWidget(app(multi(
        items: options,
        search: SelectionSearch(
          filter: (item, query) => RegExp(query).hasMatch(item.label),
        ),
      )));
      await tester.enterText(find.byType(EditableText), '(');
      await tester.pump();
      expect(tester.takeException(), isFormatException);
      expect(find.text('No results'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '(Ban');
      await tester.pump();
      tester.takeException();
      await tester.enterText(find.byType(EditableText), 'Ban');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Banana'), findsOneWidget);
    });

    testWidgets('a validator: the form gets the error', (tester) async {
      final form = GlobalKey<FormState>();
      var fail = true;
      await tester.pumpWidget(app(Form(
        key: form,
        child: ListSelectionFormField<int>(
          hintText: 'Pick',
          listItems: options,
          validator: (_) => fail ? throw StateError('no network') : 'Required',
        ),
      )));
      expect(() => form.currentState!.validate(), throwsStateError);
      fail = false;
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
      await tester.tapText('Pick');
      expect(find.text('Banana').hitTestable(), findsOneWidget);
    });

    testWidgets('a selection callback: the list keeps working', (tester) async {
      var fail = true;
      var selected = <int>[];
      await tester.pumpWidget(app(multi(
        items: options,
        onChanged: (items) {
          if (fail) throw StateError('no network');
          selected = valuesOf(items);
        },
      )));
      await tester.tapText('Apple');
      expect(tester.takeException(), isStateError);
      fail = false;
      await tester.tapText('Banana');
      expect(selected, [1, 2]);
    });
  });

  group('overlay', () {
    testWidgets('rotation moves and resizes the open list', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListView(children: [
            const SizedBox(height: 250),
            multi(items: options, mode: ListOpenMode.overlay),
            const SizedBox(height: 900),
          ]),
        ),
      ));
      await tester.pumpAndSettle();
      for (final size in const [Size(800, 400), Size(400, 800)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        final panel = tester.getRect(find.byType(SingleChildScrollView));
        final screen = Offset.zero & size;
        expect(screen.contains(panel.topLeft), isTrue, reason: '$size $panel');
        expect(screen.contains(panel.bottomRight), isTrue,
            reason: '$size $panel');
        expect(panel.width, greaterThan(size.width - 60));
      }
      expect(find.text('Apple').hitTestable(), findsOneWidget);
    });

    testWidgets('follows the width of the field', (tester) async {
      final width = ValueNotifier<double>(300);
      addTearDown(width.dispose);
      final list = multi(items: options, mode: ListOpenMode.overlay);
      await tester.pumpWidget(app(ValueListenableBuilder(
        valueListenable: width,
        builder: (_, value, child) => SizedBox(width: value, child: child),
        child: list,
      )));
      await tester.pumpAndSettle();
      double panel() =>
          tester.getSize(find.byType(CompositedTransformFollower)).width;
      expect(panel(), 300);
      width.value = 200;
      await tester.pumpAndSettle();
      expect(panel(), 200);
    });

    testWidgets('Escape goes to the dialog above the list', (tester) async {
      final expansion = ListSelectionController<int>();
      addTearDown(expansion.dispose);
      await tester.pumpWidget(app(multi(
        items: options,
        mode: ListOpenMode.overlay,
        controller: expansion,
      )));
      await tester.pumpAndSettle();
      showDialog<void>(
        context: tester.element(find.text('Pick')),
        builder: (_) => const AlertDialog(content: Text('Details')),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Details'), findsNothing);
      expect(expansion.isExpanded, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(expansion.isExpanded, isFalse);
    });

    testWidgets('can be removed while it opens or closes', (tester) async {
      for (final close in [false, true]) {
        final controller = ListSelectionController<int>();
        await tester.pumpWidget(app(multi(
          items: options,
          mode: ListOpenMode.overlay,
          open: close,
          controller: controller,
        )));
        await tester.pump();
        controller.toggle();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpWidget(app(const SizedBox()));
        await tester.pumpAndSettle();
        controller.dispose();
      }
    });
  });

  for (final mode in ListOpenMode.values) {
    testWidgets('${mode.name}: opens and closes without an animation',
        (tester) async {
      await tester.pumpWidget(app(multi(
        items: options,
        mode: mode,
        duration: Duration.zero,
        open: false,
      )));
      for (var i = 0; i < 2; i++) {
        await tester.tapText('Pick');
        expect(find.text('Apple').hitTestable(), findsOneWidget);
        await tester.tapText('Pick');
        expect(find.text('Apple').hitTestable(), findsNothing);
      }
    });

    testWidgets('${mode.name}: an empty list opens', (tester) async {
      await tester.pumpWidget(app(multi(
        items: const [],
        mode: mode,
        open: false,
        selectAll: const SelectAllOption(),
      )));
      await tester.tapText('Pick');
      await tester.tapText('Pick');
    });

    testWidgets('${mode.name}: large text fits in a narrow space',
        (tester) async {
      await tester.pumpWidget(app(MediaQuery(
        data: const MediaQueryData(
          size: Size(800, 600),
          textScaler: TextScaler.linear(3),
        ),
        child: SizedBox(
          width: 220,
          child: multi(
            items: const [
              SelectionItem(
                value: 1,
                label: 'A very long label that does not fit in one line',
                description: 'An even longer description of this item',
                leading: Icon(Icons.star),
                trailing: Icon(Icons.star),
              ),
            ],
            mode: mode,
            search: const SelectionSearch(),
            selectAll: const SelectAllOption(),
          ),
        ),
      )));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('the open mode can change while the list is open',
      (tester) async {
    for (final mode in [...ListOpenMode.values, ListOpenMode.inline]) {
      await tester.pumpWidget(app(multi(items: options, mode: mode)));
      await tester.pumpAndSettle();
      expect(find.text('Apple').hitTestable(), findsOneWidget);
    }
  });

  testWidgets('select all does not report a change when nothing changed',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(app(multi(
      items: const [SelectionItem(value: 1, label: 'Off', enabled: false)],
      selectAll: const SelectAllOption(),
      onChanged: (_) => calls++,
    )));
    await tester.tapText('Clear all');
    expect(calls, 0);
  });

  testWidgets('multi form field: reports, clears and validates on change',
      (tester) async {
    final controller = ListSelectionController<int>();
    addTearDown(controller.dispose);
    final changes = <List<int>>[];
    await tester.pumpWidget(app(MultiListSelectionFormField<int>(
      hintText: 'Pick',
      listItems: options,
      initiallyExpanded: true,
      controller: controller,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (items) => items!.isEmpty ? 'Required' : null,
      onChanged: (items) => changes.add(valuesOf(items)),
    )));
    expect(find.text('Required'), findsNothing);
    await tester.tapText('Apple');
    controller.clear();
    await tester.pumpAndSettle();
    expect(changes, [
      [1],
      <int>[],
    ]);
    expect(find.text('Required'), findsOneWidget);
  });
}
