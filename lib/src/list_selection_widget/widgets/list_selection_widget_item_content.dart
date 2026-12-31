import 'package:flutter/widgets.dart';

import '../../model/models.dart';
import '../default_style.dart';
import '../list_style.dart';
import 'item_mark.dart';
import 'list_selection_widget_items_decoration.dart';
import 'tappable.dart';

/// A row of the list. It shows the state of [item] and reports taps.
class ListSelectionWidgetItemContent<T> extends StatelessWidget {
  final SelectionItem<T> item;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;
  final ListStyle style;
  final SelectionItemBuilder<T>? itemBuilder;
  final SelectionItemStateBuilder<T>? itemStateBuilder;

  const ListSelectionWidgetItemContent({
    super.key,
    required this.item,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
    required this.style,
    this.itemBuilder,
    this.itemStateBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: isEnabled ? onTap : null,
      hasKeyboard: style.hasKeyboard,
      focusColor: style.focusColor,
      isSelected: isSelected,
      builder: (context, isFocused) => MultiSelectedWidgetItemDecoration(
        hideLines: style.hideLines,
        lineColor: style.lineColor,
        itemMargin: style.paddingData?.itemMargin,
        itemPadding: style.paddingData?.itemPadding,
        child: _buildContent(context, isFocused),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isFocused) {
    final stateBuilder = itemStateBuilder;
    if (stateBuilder != null) {
      return stateBuilder(
        context,
        SelectionItemState(
          item: item,
          isSelected: isSelected,
          isEnabled: isEnabled,
          isFocused: isFocused,
        ),
      );
    }
    // The other rows do not know that they are disabled, so they are dimmed.
    final content = itemBuilder?.call(context, item, isSelected) ??
        DefaultItemContent(item: item, isSelected: isSelected, style: style);
    if (isEnabled) return content;
    return Opacity(opacity: DefaultStyle.disabledOpacity, child: content);
  }
}

/// The built-in content of a row.
class DefaultItemContent extends StatelessWidget {
  // From this text size, 'trailing' goes below the label, because both do not
  // fit side by side on a phone.
  static const double _baseSize = 14;
  static const double _largeSize = _baseSize * 1.5;

  final SelectionItem<Object?> item;
  final bool isSelected;
  final ListStyle style;

  const DefaultItemContent({
    super.key,
    required this.item,
    required this.isSelected,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final leading = item.leading;
    final trailing = item.trailing;
    final isTextLarge =
        MediaQuery.textScalerOf(context).scale(_baseSize) >= _largeSize;
    return Row(
      children: [
        ItemMark(isSelected: isSelected, style: style.iconStyle),
        if (leading != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: leading,
          ),
        Expanded(
          child: trailing != null && isTextLarge
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_buildTexts(context), trailing],
                )
              : _buildTexts(context),
        ),
        if (trailing != null && !isTextLarge)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: trailing,
          ),
      ],
    );
  }

  Widget _buildTexts(BuildContext context) {
    final label = Text(item.label, style: style.readable(context, _labelStyle));
    final description = item.description;
    if (description == null) return label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label,
        Text(
          description,
          style: style.readable(
            context,
            style.textStyle?.descriptionStyle ??
                const TextStyle(color: DefaultStyle.darkGrey, fontSize: 12),
          ),
        ),
      ],
    );
  }

  TextStyle get _labelStyle {
    if (isSelected) {
      return style.textStyle?.selectedItemTextStyle ??
          const TextStyle(fontWeight: FontWeight.w500);
    }
    return style.textStyle?.itemTextStyle ??
        const TextStyle(
          color: DefaultStyle.black,
          fontWeight: FontWeight.normal,
        );
  }
}
