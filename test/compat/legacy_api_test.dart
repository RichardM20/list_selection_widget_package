// Uses the API of 1.0.1 and 1.1.x on purpose. If this file stops compiling, an
// existing app would stop compiling too.
// ignore_for_file: deprecated_member_use_from_same_package
// ignore_for_file: deprecated_export_use

import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget.dart';

import '../helpers.dart';

void main() {
  test('the main import still exports Material and dart:async', () {
    expect(Colors.red, isA<Color>());
    expect(Icons.star, isA<IconData>());
    expect(Timer.run, isNotNull);
  });

  testWidgets('tailingIcon (removed in 1.1.0) works again', (tester) async {
    const style = IconStyleData(tailingIcon: Icon(Icons.star));
    expect(style.trailingIcon, isNotNull);
    expect(style.tailingIcon, same(style.trailingIcon));

    await tester.pumpWidget(wrap(ListSelectionWidget.single(
      hintText: 'Pick one',
      listItems: fruits,
      selectedValue: null,
      onSingleItemSelected: (_) {},
      iconStyle: style,
    )));
    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  test('trailingIcon wins over tailingIcon', () {
    const style = IconStyleData(
      trailingIcon: Icon(Icons.add),
      tailingIcon: Icon(Icons.star),
    );
    expect((style.trailingIcon! as Icon).icon, Icons.add);
  });

  testWidgets('the generic constructor still works', (tester) async {
    SelectionItem<int>? selected;
    await tester.pumpWidget(wrap(ListSelectionWidget<int>(
      hintText: 'Pick one',
      listItems: fruits,
      isMultiSelection: false,
      onSingleItemSelected: (item) => selected = item,
      initiallyExpanded: true,
    )));
    await tester.tap(listRow('Banana'));
    expect(selected?.value, 2);
  });
}
