import 'package:flutter/widgets.dart';

import '../model/models.dart';

/// Sets the default style of every list below it.
///
/// What a list sets itself wins over the theme.
class ListSelectionTheme extends InheritedWidget {
  /// The style to apply.
  final ListSelectionThemeData data;

  /// Creates a theme.
  const ListSelectionTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The closest theme, or an empty one.
  static ListSelectionThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ListSelectionTheme>()?.data ??
      const ListSelectionThemeData();

  @override
  bool updateShouldNotify(ListSelectionTheme oldWidget) =>
      data != oldWidget.data;
}

/// The style that a [ListSelectionTheme] applies.
@immutable
class ListSelectionThemeData {
  /// The decoration of the whole widget.
  final Decoration? decoration;

  /// The decoration of the list when it opens over the page.
  final Decoration? overlayDecoration;

  /// The style of the title and item icons.
  final IconStyleData? iconStyle;

  /// The text styles.
  final TextStyleData? textStyle;

  /// The padding of each part.
  final PaddingData? paddingData;

  /// Whether to hide the lines between items.
  final bool? hideLines;

  /// The color of the lines between items.
  final Color? lineColor;

  /// The color of the frame around the row that has the keyboard focus.
  final Color? focusColor;

  /// The maximum height of the open list.
  final double? maxHeight;

  /// Where the lists open.
  final ListOpenMode? openMode;

  /// Whether the lists can be used with the keyboard.
  final bool? keyboardNavigation;

  /// Creates a theme from individual values.
  const ListSelectionThemeData({
    this.decoration,
    this.overlayDecoration,
    this.iconStyle,
    this.textStyle,
    this.paddingData,
    this.hideLines,
    this.lineColor,
    this.focusColor,
    this.maxHeight,
    this.openMode,
    this.keyboardNavigation,
  });

  /// Creates a theme from the colors of the app.
  ///
  /// With Material, take them from `Theme.of(context).colorScheme`: `surface`,
  /// `onSurface`, `primary`, `outlineVariant` and `error`.
  factory ListSelectionThemeData.fromColors({
    required Color surface,
    required Color onSurface,
    required Color primary,
    required Color outline,
    required Color error,
    SelectionMark mark = SelectionMark.check,
    double borderRadius = 8,
    bool? keyboardNavigation,
    ListOpenMode? openMode,
  }) {
    final text = TextStyle(color: onSurface);
    final muted = onSurface.withAlpha(0xB3);
    return ListSelectionThemeData(
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: outline),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      iconStyle: IconStyleData(
        titleIconCollapsedColor: muted,
        titleIconExpandedColor: primary,
        selectedIconColor: primary,
        unselectedIconColor: muted,
        backgroundSelectedIconColor: surface,
        mark: mark,
      ),
      textStyle: TextStyleData(
        titleStyle: text,
        itemTextStyle: text,
        selectedItemTextStyle: text.copyWith(fontWeight: FontWeight.w500),
        descriptionStyle: TextStyle(color: muted, fontSize: 12),
        searchStyle: text,
        errorStyle: TextStyle(color: error, fontSize: 12),
      ),
      lineColor: outline,
      focusColor: primary,
      keyboardNavigation: keyboardNavigation,
      openMode: openMode,
    );
  }
}
