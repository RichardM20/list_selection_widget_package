import 'package:flutter/widgets.dart';

import '../model/models.dart';
import '../theme/list_selection_theme.dart';
import 'list_selection_widget_base.dart';
import 'readable_text_style.dart';

/// The style of one list, after applying the theme to what the list sets.
class ListStyle {
  final Decoration? decoration;
  final Decoration? overlayDecoration;
  final IconStyleData? iconStyle;
  final TextStyleData? textStyle;
  final PaddingData? paddingData;
  final bool hideLines;
  final Color? lineColor;
  final Color? focusColor;
  final double? maxHeight;
  final bool hasKeyboard;
  final ListOpenMode openMode;

  ListStyle.resolve(
    ListSelectionWidgetBase<Object?> widget,
    ListSelectionThemeData theme,
  )   : decoration = widget.decoration ?? theme.decoration,
        overlayDecoration = widget.overlayDecoration ?? theme.overlayDecoration,
        iconStyle = _merge(
          widget.iconStyle,
          theme.iconStyle,
          (own, fallback) => own.withFallback(fallback),
        ),
        textStyle = _merge(
          widget.textStyle,
          theme.textStyle,
          (own, fallback) => own.withFallback(fallback),
        ),
        paddingData = _merge(
          widget.paddingData,
          theme.paddingData,
          (own, fallback) => own.withFallback(fallback),
        ),
        hideLines = widget.hideLines ?? theme.hideLines ?? false,
        lineColor = theme.lineColor,
        focusColor = theme.focusColor,
        maxHeight = widget.maxHeight ?? theme.maxHeight,
        openMode = widget.openMode ?? theme.openMode ?? ListOpenMode.inline,
        hasKeyboard =
            widget.keyboardNavigation ?? theme.keyboardNavigation ?? false;

  /// Returns [style], readable on whatever is behind the list.
  TextStyle readable(BuildContext context, TextStyle style) =>
      decoration == null ? readableOnDefaultBox(context, style) : style;

  static S? _merge<S>(S? own, S? fallback, S Function(S, S) merge) {
    if (own == null || fallback == null) return own ?? fallback;
    return merge(own, fallback);
  }
}
