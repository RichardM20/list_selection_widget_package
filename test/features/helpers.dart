// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';

const options = [
  SelectionItem(value: 1, label: 'Apple', description: 'Red fruit'),
  SelectionItem(value: 2, label: 'Banana'),
  SelectionItem(value: 3, label: 'Cherry', enabled: false),
  SelectionItem(value: 4, label: 'Date'),
];

List<int> valuesOf(List<SelectionItem<int>> items) =>
    [for (final item in items) item.value];

Widget app(Widget child) => MaterialApp(
      home: Material(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(child: child),
        ),
      ),
    );

extension Taps on WidgetTester {
  Future<void> tapText(String text) async {
    await tap(find.text(text).last);
    await pumpAndSettle();
  }
}
