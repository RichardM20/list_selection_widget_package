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

  /// Whether the item can be tapped.
  final bool enabled;

  /// A second line of text under [label].
  final String? description;

  /// A widget before [label], such as an icon or an avatar.
  final Widget? leading;

  /// A widget at the end of the row, such as a price. With a large text size it
  /// goes below [label], so that both fit on a phone.
  final Widget? trailing;

  /// Creates an item.
  const SelectionItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.description,
    this.leading,
    this.trailing,
  });
}

/// Builds an item row from its full state.
typedef SelectionItemStateBuilder<T> = Widget Function(
  BuildContext context,
  SelectionItemState<T> state,
);

/// Builds the content of the title row.
typedef SelectionHeaderBuilder<T> = Widget Function(
  BuildContext context,
  SelectionHeaderState<T> state,
);

/// What an item row has to show.
@immutable
class SelectionItemState<T> {
  /// The item of the row.
  final SelectionItem<T> item;

  /// Whether the item is selected.
  final bool isSelected;

  /// Whether a tap on the item has an effect. It is false when the item is
  /// disabled, and when the maximum number of selections was reached.
  final bool isEnabled;

  /// Whether the row has the keyboard focus.
  final bool isFocused;

  /// Creates the state of a row.
  const SelectionItemState({
    required this.item,
    required this.isSelected,
    required this.isEnabled,
    required this.isFocused,
  });
}

/// What the title row has to show.
@immutable
class SelectionHeaderState<T> {
  /// The selected items.
  final List<SelectionItem<T>> selectedItems;

  /// Whether the list is open.
  final bool isExpanded;

  /// Whether the widget can be used.
  final bool isEnabled;

  /// Whether the title row has the keyboard focus.
  final bool isFocused;

  /// Creates the state of the title row.
  const SelectionHeaderState({
    required this.selectedItems,
    required this.isExpanded,
    required this.isEnabled,
    required this.isFocused,
  });
}

/// Where the list opens.
enum ListOpenMode {
  /// Inside the page. What is below moves down. This is the default.
  inline,

  /// Over the page. What is below stays in its place.
  ///
  /// The list goes above the field when there is no room below. A tap outside,
  /// Escape and the back button close it.
  overlay,
}

/// How the built-in rows show whether an item is selected.
enum SelectionMark {
  /// A blue or grey arrow. This is the default.
  arrow,

  /// A check on selected items and nothing on the others.
  check,

  /// A radio button. It suits single selection.
  radio,

  /// A checkbox. It suits multiple selection.
  checkbox,

  /// No mark. Selected items differ only in their text style.
  none,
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

  /// Replaces the default icon of every item, selected or not.
  final Widget? selectionCustomIcon;

  /// Replaces the icon of a selected item. It is shown as is, without the
  /// circle behind it.
  final Widget? selectedIcon;

  /// Replaces the icon of an item that is not selected. It is shown as is,
  /// without the circle behind it.
  final Widget? unselectedIcon;

  /// The built-in mark of the items. [selectedIcon], [unselectedIcon] and
  /// [selectionCustomIcon] replace it.
  final SelectionMark? mark;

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
    this.selectedIcon,
    this.unselectedIcon,
    this.mark,
    this.allowDefaultRotation = true,
  }) : trailingIcon = trailingIcon ?? tailingIcon;

  /// The old misspelled name of [trailingIcon].
  @Deprecated('Use trailingIcon instead. It will be removed in 2.0.0.')
  Widget? get tailingIcon => trailingIcon;

  /// Returns this style with the values that it lacks taken from [fallback].
  IconStyleData withFallback(IconStyleData fallback) {
    return IconStyleData(
      // A deprecated color set here wins over any color of the fallback.
      titleIconCollapsedColor: titleIconCollapsedColor ??
          expandedIconColor ??
          fallback.titleIconCollapsedColor ??
          fallback.expandedIconColor,
      titleIconExpandedColor: titleIconExpandedColor ??
          collapsedIconColor ??
          fallback.titleIconExpandedColor ??
          fallback.collapsedIconColor,
      selectedIconColor: selectedIconColor ?? fallback.selectedIconColor,
      backgroundSelectedIconColor:
          backgroundSelectedIconColor ?? fallback.backgroundSelectedIconColor,
      unselectedIconColor: unselectedIconColor ?? fallback.unselectedIconColor,
      trailingIcon: trailingIcon ?? fallback.trailingIcon,
      selectionCustomIcon: selectionCustomIcon ?? fallback.selectionCustomIcon,
      selectedIcon: selectedIcon ?? fallback.selectedIcon,
      unselectedIcon: unselectedIcon ?? fallback.unselectedIcon,
      mark: mark ?? fallback.mark,
      allowDefaultRotation:
          allowDefaultRotation == true && fallback.allowDefaultRotation == true,
    );
  }
}

/// The text styles of the title and the items.
class TextStyleData {
  /// The style of the title.
  final TextStyle? titleStyle;

  /// The style of an item that is not selected.
  final TextStyle? itemTextStyle;

  /// The style of a selected item.
  final TextStyle? selectedItemTextStyle;

  /// The style of [SelectionItem.description].
  final TextStyle? descriptionStyle;

  /// The style of the search text.
  final TextStyle? searchStyle;

  /// The style of the error of a form field.
  final TextStyle? errorStyle;

  /// Creates a text style.
  const TextStyleData({
    this.titleStyle,
    this.itemTextStyle,
    this.selectedItemTextStyle,
    this.descriptionStyle,
    this.searchStyle,
    this.errorStyle,
  });

  /// Returns this style with the values that it lacks taken from [fallback].
  TextStyleData withFallback(TextStyleData fallback) {
    return TextStyleData(
      titleStyle: titleStyle ?? fallback.titleStyle,
      itemTextStyle: itemTextStyle ?? fallback.itemTextStyle,
      selectedItemTextStyle:
          selectedItemTextStyle ?? fallback.selectedItemTextStyle,
      descriptionStyle: descriptionStyle ?? fallback.descriptionStyle,
      searchStyle: searchStyle ?? fallback.searchStyle,
      errorStyle: errorStyle ?? fallback.errorStyle,
    );
  }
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

  /// Returns this configuration with the values that it lacks taken from
  /// [fallback].
  PaddingData withFallback(PaddingData fallback) {
    return PaddingData(
      contentPadding: contentPadding ?? fallback.contentPadding,
      titlePadding: titlePadding ?? fallback.titlePadding,
      itemPadding: itemPadding ?? fallback.itemPadding,
      itemMargin: itemMargin ?? fallback.itemMargin,
    );
  }
}
