import '../model/models.dart';

/// Holds which items are selected and how a tap changes them.
///
/// Each selection mode is a subclass, so a new mode does not change the
/// widgets. It knows nothing about the UI.
abstract class Selection<T> {
  /// The selected items, in the order in which they are shown in the title.
  List<SelectionItem<T>> get items;

  /// Whether a tap on [item] is allowed.
  bool canToggle(SelectionItem<T> item) => item.enabled;

  /// Selects nothing.
  void clear();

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
  void clear() => _selected = null;

  @override
  bool toggle(SelectionItem<T> item) {
    if (contains(item)) return false;
    _selected = item;
    return true;
  }
}

/// A selection of any number of items.
class MultiSelection<T> extends Selection<T> {
  /// Starts with the [options] that match a value in [selected]. When several
  /// options have the same value, the first one is used.
  MultiSelection({
    required List<SelectionItem<T>> options,
    List<SelectionItem<T>> selected = const [],
    this.maxSelections,
  }) : _selected = _match(options, selected);

  /// How many items can be selected, or null when there is no limit.
  int? maxSelections;

  final List<SelectionItem<T>> _selected;

  static List<SelectionItem<T>> _match<T>(
    List<SelectionItem<T>> options,
    List<SelectionItem<T>> selected,
  ) {
    // The set keeps long selections fast. The second check is for values that
    // define == without hashCode.
    final values = {for (final item in selected) item.value};
    final added = <T>{};
    return [
      for (final option in options)
        if ((values.contains(option.value) ||
                selected.any((item) => item.value == option.value)) &&
            added.add(option.value))
          option,
    ];
  }

  /// Whether no more items can be selected.
  bool get isFull {
    final max = maxSelections;
    return max != null && _selected.length >= max;
  }

  @override
  bool canToggle(SelectionItem<T> item) =>
      super.canToggle(item) && (contains(item) || !isFull);

  @override
  void clear() => _selected.clear();

  /// Whether [selectAll] would select anything.
  bool canSelectMore(Iterable<SelectionItem<T>> items) =>
      !isFull && items.any((item) => item.enabled && !contains(item));

  /// Selects the enabled [items], up to [maxSelections].
  void selectAll(Iterable<SelectionItem<T>> items) {
    final values = {for (final item in _selected) item.value};
    for (final item in items) {
      if (isFull) return;
      if (item.enabled && values.add(item.value)) _selected.add(item);
    }
  }

  /// Removes the enabled [items] from the selection.
  void deselectAll(Iterable<SelectionItem<T>> items) {
    final values = {
      for (final item in items)
        if (item.enabled) item.value,
    };
    _selected.removeWhere((item) => values.contains(item.value));
  }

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
