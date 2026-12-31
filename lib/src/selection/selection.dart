import '../model/models.dart';

/// Holds which items are selected and how a tap changes them.
///
/// Each selection mode is a subclass, so a new mode does not change the
/// widgets. It knows nothing about the UI.
abstract class Selection<T> {
  /// The selected items, in the order in which they are shown in the title.
  List<SelectionItem<T>> get items;

  /// Applies a tap on [item] and returns whether the selection changed.
  bool toggle(SelectionItem<T> item);

  /// Whether [item] is selected. Items are matched by value.
  bool contains(SelectionItem<T> item);
}

/// A selection of at most one item.
class SingleSelection<T> extends Selection<T> {
  /// Starts with [selected]. When [options] has an item with the same value,
  /// that item is used, so its label is up to date.
  SingleSelection({
    required List<SelectionItem<T>> options,
    SelectionItem<T>? selected,
  }) : _selected = selected == null
            ? null
            : options.firstWhere(
                (option) => option.value == selected.value,
                orElse: () => selected,
              );

  SelectionItem<T>? _selected;

  @override
  List<SelectionItem<T>> get items {
    final selected = _selected;
    return selected == null ? [] : [selected];
  }

  @override
  bool contains(SelectionItem<T> item) {
    final selected = _selected;
    return selected != null && selected.value == item.value;
  }

  @override
  bool toggle(SelectionItem<T> item) {
    if (contains(item)) return false;
    _selected = item;
    return true;
  }
}

/// A selection of any number of items.
class MultiSelection<T> extends Selection<T> {
  /// Starts with the [options] that match a value in [selected].
  MultiSelection({
    required List<SelectionItem<T>> options,
    List<SelectionItem<T>> selected = const [],
  }) : _selected = [
          for (final option in options)
            if (selected.any((item) => item.value == option.value)) option,
        ];

  final List<SelectionItem<T>> _selected;

  @override
  List<SelectionItem<T>> get items => List.unmodifiable(_selected);

  @override
  bool contains(SelectionItem<T> item) =>
      _selected.any((selected) => selected.value == item.value);

  @override
  bool toggle(SelectionItem<T> item) {
    if (contains(item)) {
      _selected.removeWhere((selected) => selected.value == item.value);
    } else {
      _selected.add(item);
    }
    return true;
  }
}
