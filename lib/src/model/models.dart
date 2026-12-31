import 'package:flutter/widgets.dart';

/// Builds the title text from the selected items.
typedef SelectionTitleBuilder<T> = String Function(
  List<SelectionItem<T>> selectedItems,
);

/// Builds the content of an item row.
typedef SelectionItemBuilder<T> = Widget Function(
  BuildContext context,
  SelectionItem<T> item,
  bool isSelected,
);

/// An item of the list. Two items are the same item when their [value] is equal.
class SelectionItem<T> {
  /// The value that identifies the item.
  final T value;

  /// The text shown for the item.
  final String label;

  /// Creates an item.
  const SelectionItem({required this.value, required this.label});
}

/// The style of the title icon and the item icons.
class IconStyleData {
  /// The color of the default title icon while the list is collapsed.
  final Color? titleIconCollapsedColor;

  /// The color of the default title icon while the list is expanded.
  final Color? titleIconExpandedColor;

  /// The color of the title icon while the list is **expanded**.
  @Deprecated(
    'Use titleIconExpandedColor instead. Despite its name, collapsedIconColor '
    'colors the icon while the list is expanded. It will be removed in 2.0.0.',
  )
  final Color? collapsedIconColor;

  /// The color of the title icon while the list is **collapsed**.
  @Deprecated(
    'Use titleIconCollapsedColor instead. Despite its name, expandedIconColor '
    'colors the icon while the list is collapsed. It will be removed in 2.0.0.',
  )
  final Color? expandedIconColor;

  /// The color of the default icon of a selected item.
  final Color? selectedIconColor;

  /// The color behind the icon of a selected item.
  final Color? backgroundSelectedIconColor;

  /// The color of the default icon of an item that is not selected.
  final Color? unselectedIconColor;

  /// Replaces the default title icon.
  final Widget? trailingIcon;

  /// Replaces the default icon of every item.
  final Widget? selectionCustomIcon;

  /// Whether the title icon rotates when the list opens or closes.
  final bool? allowDefaultRotation;

  /// Creates an icon style.
  const IconStyleData({
    this.titleIconCollapsedColor,
    this.titleIconExpandedColor,
    @Deprecated(
      'Use titleIconExpandedColor instead. Despite its name, collapsedIconColor '
      'colors the icon while the list is expanded. It will be removed in 2.0.0.',
    )
    this.collapsedIconColor,
    @Deprecated(
      'Use titleIconCollapsedColor instead. Despite its name, expandedIconColor '
      'colors the icon while the list is collapsed. It will be removed in 2.0.0.',
    )
    this.expandedIconColor,
    this.selectedIconColor,
    this.backgroundSelectedIconColor,
    this.unselectedIconColor,
    Widget? trailingIcon,
    @Deprecated('Use trailingIcon instead. It will be removed in 2.0.0.')
    Widget? tailingIcon,
    this.selectionCustomIcon,
    this.allowDefaultRotation = true,
  }) : trailingIcon = trailingIcon ?? tailingIcon;

  /// The old misspelled name of [trailingIcon].
  @Deprecated('Use trailingIcon instead. It will be removed in 2.0.0.')
  Widget? get tailingIcon => trailingIcon;
}

/// The text styles of the title and the items.
class TextStyleData {
  /// The style of the title.
  final TextStyle? titleStyle;

  /// The style of an item that is not selected.
  final TextStyle? itemTextStyle;

  /// The style of a selected item.
  final TextStyle? selectedItemTextStyle;

  /// Creates a text style.
  const TextStyleData({
    this.titleStyle,
    this.itemTextStyle,
    this.selectedItemTextStyle,
  });
}

/// The padding of each part of the widget.
class PaddingData {
  /// The padding around the title and the list.
  final EdgeInsets? contentPadding;

  /// The padding of the title row.
  final EdgeInsets? titlePadding;

  /// The padding inside each item row.
  final EdgeInsetsGeometry? itemPadding;

  /// The margin around each item row.
  final EdgeInsetsGeometry? itemMargin;

  /// Creates a padding configuration.
  const PaddingData({
    this.contentPadding,
    this.titlePadding,
    this.itemPadding,
    this.itemMargin,
  });
}
