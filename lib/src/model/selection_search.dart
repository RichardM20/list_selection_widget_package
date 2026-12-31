import 'package:flutter/widgets.dart';

import 'models.dart';

/// Decides whether [item] matches the text that the user typed.
typedef SelectionFilter<T> = bool Function(SelectionItem<T> item, String query);

/// Builds a search field. It must use [controller] for its text.
typedef SelectionSearchFieldBuilder = Widget Function(
  BuildContext context,
  TextEditingController controller,
);

/// Adds a search field above the items.
@immutable
class SelectionSearch<T> {
  /// The text shown in the empty search field.
  final String hintText;

  /// The text shown when no item matches.
  final String emptyText;

  /// Decides which items match. By default, an item matches when its label or
  /// its description contains the text, ignoring case.
  final SelectionFilter<T>? filter;

  /// Replaces the built-in field, for example with a Material `TextField`.
  final SelectionSearchFieldBuilder? fieldBuilder;

  /// Replaces [emptyText].
  final WidgetBuilder? emptyBuilder;

  /// Creates a search configuration.
  const SelectionSearch({
    this.hintText = 'Search',
    this.emptyText = 'No results',
    this.filter,
    this.fieldBuilder,
    this.emptyBuilder,
  });

  /// Returns the [items] that match [query].
  ///
  /// If [filter] throws, for example because the text is not a valid regular
  /// expression yet, the error is reported and no item matches. The user can
  /// then correct the text.
  List<SelectionItem<T>> apply(List<SelectionItem<T>> items, String query) {
    final text = query.trim();
    if (text.isEmpty) return items;
    final matches = filter ?? _containsText;
    try {
      return [
        for (final item in items)
          if (matches(item, text)) item,
      ];
    } catch (exception, stack) {
      FlutterError.reportError(FlutterErrorDetails(
        exception: exception,
        stack: stack,
        library: 'list_selection_widget',
        context: ErrorDescription('while filtering the items of a search'),
      ));
      return [];
    }
  }

  static bool _containsText(SelectionItem<Object?> item, String query) {
    final text = query.toLowerCase();
    return item.label.toLowerCase().contains(text) ||
        (item.description?.toLowerCase().contains(text) ?? false);
  }
}

/// Adds a row above the items that selects or clears all of them.
///
/// It acts on the enabled items that match the search.
@immutable
class SelectAllOption {
  /// The text while some items can still be selected.
  final String selectLabel;

  /// The text when nothing else can be selected.
  final String clearLabel;

  /// Creates the row.
  const SelectAllOption({
    this.selectLabel = 'Select all',
    this.clearLabel = 'Clear all',
  });
}
