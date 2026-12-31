// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

import 'helpers.dart';

void main() {
  Widget multi({
    IconStyleData? iconStyle,
    SelectionHeaderBuilder<int>? headerBuilder,
    List<SelectionItem<int>> items = options,
    TextStyleData? textStyle,
  }) =>
      ListSelectionWidget<int>.multi(
        hintText: 'Pick',
        listItems: items,
        multiSelectValues: [items.first],
        onMultiItemsSelected: (_) {},
        initiallyExpanded: true,
        iconStyle: iconStyle,
        textStyle: textStyle,
        headerBuilder: headerBuilder,
      );

  testWidgets('selected and unselected icons are separate', (tester) async {
    await tester.pumpWidget(app(multi(
      iconStyle: const IconStyleData(
        selectedIcon: Icon(Icons.star),
        unselectedIcon: Icon(Icons.star_border),
      ),
    )));
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNWidgets(3));
  });

  testWidgets('each mark shows its icons', (tester) async {
    Future<void> expectMark(
        SelectionMark mark, IconData on, IconData? off) async {
      await tester.pumpWidget(app(multi(iconStyle: IconStyleData(mark: mark))));
      expect(find.byIcon(on), findsOneWidget);
      if (off != null) expect(find.byIcon(off), findsNWidgets(3));
    }

    await expectMark(SelectionMark.check, Icons.check_rounded, null);
    await expectMark(SelectionMark.radio, Icons.radio_button_checked_rounded,
        Icons.radio_button_unchecked_rounded);
    await expectMark(SelectionMark.checkbox, Icons.check_box_rounded,
        Icons.check_box_outline_blank_rounded);
  });

  testWidgets('headerBuilder replaces the title and still opens',
      (tester) async {
    await tester.pumpWidget(app(multi(
      headerBuilder: (_, state) => Text(
        '${state.selectedItems.length} ${state.isExpanded ? 'open' : 'closed'}',
      ),
    )));
    expect(find.byType(AnimatedRotation), findsNothing);
    await tester.tapText('1 open');
    expect(find.text('1 closed'), findsOneWidget);
  });

  testWidgets('shows the description, leading and trailing', (tester) async {
    await tester.pumpWidget(app(multi(items: const [
      SelectionItem(
        value: 1,
        label: 'Express',
        description: 'Tomorrow',
        leading: Icon(Icons.bolt),
        trailing: Text('9.99'),
      ),
    ])));
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
    expect(find.text('9.99'), findsOneWidget);
  });

  testWidgets('the theme applies and the widget wins over it', (tester) async {
    await tester.pumpWidget(app(ListSelectionTheme(
      data: ListSelectionThemeData.fromColors(
        surface: Colors.black,
        onSurface: Colors.white,
        primary: Colors.teal,
        outline: Colors.white24,
        error: Colors.red,
      ),
      child: multi(
        textStyle: const TextStyleData(
          titleStyle: TextStyle(color: Colors.amber),
        ),
      ),
    )));
    Color? colorOf(Finder finder) => tester.widget<Text>(finder).style?.color;
    expect(colorOf(find.text('Apple').first), Colors.amber);
    expect(colorOf(find.text('Banana')), Colors.white);
    expect(tester.widget<Icon>(find.byIcon(Icons.check_rounded)).color,
        Colors.teal);
  });

  testWidgets('the padding comes from the theme, which can change',
      (tester) async {
    Widget build(double padding) => app(ListSelectionTheme(
          data: ListSelectionThemeData(
            paddingData: PaddingData(
              contentPadding: EdgeInsets.all(padding),
              itemMargin: const EdgeInsets.only(left: 100),
            ),
          ),
          child: ListSelectionWidget<int>.single(
            hintText: 'Pick',
            listItems: options,
            selectedValue: null,
            onSingleItemSelected: (_) {},
            initiallyExpanded: true,
            paddingData: const PaddingData(titlePadding: EdgeInsets.zero),
          ),
        ));
    await tester.pumpWidget(build(30));
    expect(tester.getTopLeft(find.text('Pick')), const Offset(30, 30));
    expect(tester.getTopLeft(find.text('Apple')).dx, greaterThan(130));
    await tester.pumpWidget(build(5));
    expect(tester.getTopLeft(find.text('Pick')), const Offset(5, 5));
  });

  testWidgets('the trailing widget goes below the label with large text',
      (tester) async {
    Future<Offset> gap(double scale) async {
      await tester.pumpWidget(app(MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: multi(items: const [
          SelectionItem(value: 1, label: 'Express', trailing: Text('9.99')),
        ]),
      )));
      return tester.getTopLeft(find.text('9.99')) -
          tester.getTopLeft(find.text('Express').last);
    }

    expect((await gap(1)).dy, 0);
    expect((await gap(2)).dx, 0);
  });

  test('a deprecated color wins over the theme', () {
    // ignore: deprecated_member_use_from_same_package
    const own = IconStyleData(collapsedIconColor: Colors.red);
    const theme = IconStyleData(titleIconExpandedColor: Colors.blue);
    expect(own.withFallback(theme).titleIconExpandedColor, Colors.red);
  });

  testWidgets('works inside a dialog with every row built', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: AlertDialog(
        content: ListSelectionWidget<int>.multi(
          hintText: 'Pick',
          listItems: options,
          multiSelectValues: const [],
          onMultiItemsSelected: (_) {},
          initiallyExpanded: true,
          keyboardNavigation: true,
          search: const SelectionSearch(),
          selectAll: const SelectAllOption(),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });
}
