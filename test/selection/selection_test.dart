import 'package:flutter_test/flutter_test.dart';
import 'package:list_selection_widget/list_selection_widget_core.dart';
import 'package:list_selection_widget/src/selection/selection.dart';

void main() {
  const a = SelectionItem(value: 1, label: 'A');
  const b = SelectionItem(value: 2, label: 'B');
  const oldA = SelectionItem(value: 1, label: 'Old A');

  group('SingleSelection', () {
    test('replaces the item and reports whether it changed', () {
      final selection = SingleSelection(options: [a, b]);
      expect(selection.items, isEmpty);
      expect(selection.toggle(a), isTrue);
      expect(selection.toggle(a), isFalse);
      expect(selection.toggle(b), isTrue);
      expect(selection.items, [b]);
    });

    test('uses the option with the same value', () {
      expect(SingleSelection(options: [a], selected: oldA).items, [a]);
      expect(SingleSelection(options: [b], selected: oldA).items, [oldA]);
    });
  });

  group('MultiSelection', () {
    test('adds and removes items', () {
      final selection = MultiSelection(options: [a, b], selected: [oldA]);
      expect(selection.items, [a]);
      expect(selection.toggle(b), isTrue);
      expect(selection.items, [a, b]);
      expect(selection.toggle(oldA), isTrue);
      expect(selection.items, [b]);
    });

    test('drops selected values that are not options', () {
      expect(MultiSelection(options: [b], selected: [a]).items, isEmpty);
    });
  });
}
