// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

import 'helpers.dart';

void main() {
  testWidgets('single: validates, saves, clears and resets', (tester) async {
    final form = GlobalKey<FormState>();
    final controller = ListSelectionController<int>();
    addTearDown(controller.dispose);
    final changes = <int?>[];
    int? saved;
    await tester.pumpWidget(app(Form(
      key: form,
      child: ListSelectionFormField<int>(
        hintText: 'Pick',
        listItems: options,
        controller: controller,
        validator: (item) => item == null ? 'Required' : null,
        onSaved: (item) => saved = item?.value,
        onChanged: (item) => changes.add(item?.value),
      ),
    )));

    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);

    await tester.tapText('Pick');
    await tester.tapText('Banana');
    expect(controller.isExpanded, isFalse);
    expect(form.currentState!.validate(), isTrue);
    form.currentState!.save();
    expect(saved, 2);
    await tester.pump();
    expect(find.text('Required'), findsNothing);

    controller.clear();
    await tester.pump();
    expect(changes, [2, null]);
    expect(form.currentState!.validate(), isFalse);

    await tester.tapText('Pick');
    await tester.tapText('Banana');
    form.currentState!.reset();
    await tester.pumpAndSettle();
    expect(find.text('Pick'), findsOneWidget);
  });

  testWidgets('multi: validates, saves and resets', (tester) async {
    final form = GlobalKey<FormState>();
    var saved = <int>[];
    await tester.pumpWidget(app(Form(
      key: form,
      child: MultiListSelectionFormField<int>(
        hintText: 'Pick',
        listItems: options,
        initialValue: [options[0]],
        initiallyExpanded: true,
        validator: (items) => items!.length < 2 ? 'Pick two' : null,
        onSaved: (items) => saved = valuesOf(items!),
      ),
    )));
    expect(form.currentState!.validate(), isFalse);
    await tester.tapText('Date');
    expect(form.currentState!.validate(), isTrue);
    form.currentState!.save();
    expect(saved, [1, 4]);
    form.currentState!.reset();
    await tester.pumpAndSettle();
    expect(form.currentState!.validate(), isFalse);
  });

  testWidgets('a disabled field cannot be opened', (tester) async {
    await tester.pumpWidget(app(ListSelectionFormField<int>(
      hintText: 'Pick',
      listItems: options,
      enabled: false,
    )));
    await tester.tapText('Pick');
    expect(find.text('Apple').hitTestable(), findsNothing);
  });
}
