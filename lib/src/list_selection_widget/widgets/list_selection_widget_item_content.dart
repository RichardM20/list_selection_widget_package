import 'package:flutter/widgets.dart';

import '../../model/models.dart';
import '../default_style.dart';
import '../readable_text_style.dart';
import 'icon.dart';
import 'list_selection_widget_items_decoration.dart';

/// A row of the list. It shows whether [item] is selected and reports taps.
class ListSelectionWidgetItemContent<T> extends StatelessWidget {
  final SelectionItem<T> item;
  final bool isSelected;
  final VoidCallback onTap;

  /// Whether the widget has its default white box behind it.
  final bool hasDefaultDecoration;
  final bool? hideLines;
  final IconStyleData? iconStyle;
  final TextStyleData? textStyle;
  final PaddingData? paddingData;
  final SelectionItemBuilder<T>? itemBuilder;

  const ListSelectionWidgetItemContent({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.hasDefaultDecoration,
    this.hideLines,
    this.iconStyle,
    this.textStyle,
    this.paddingData,
    this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MultiSelectedWidgetItemDecoration(
          hideLines: hideLines,
          itemMargin: paddingData?.itemMargin,
          itemPadding: paddingData?.itemPadding,
          child: itemBuilder?.call(context, item, isSelected) ??
              Row(
                children: [
                  _buildIcon(),
                  Expanded(
                      child: Text(
                    item.label,
                    style: hasDefaultDecoration
                        ? readableOnDefaultBox(context, _labelStyle)
                        : _labelStyle,
                  )),
                ],
              ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      margin: const EdgeInsetsDirectional.only(end: 10),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected
            ? iconStyle?.backgroundSelectedIconColor ?? DefaultStyle.white
            : DefaultStyle.grey100,
        shape: BoxShape.circle,
      ),
      child: IconContent(
        icon: iconStyle?.selectionCustomIcon,
        color: isSelected
            ? iconStyle?.selectedIconColor ?? DefaultStyle.blue
            : iconStyle?.unselectedIconColor ?? DefaultStyle.grey,
      ),
    );
  }

  TextStyle get _labelStyle {
    if (isSelected) {
      return textStyle?.selectedItemTextStyle ??
          const TextStyle(fontWeight: FontWeight.w500);
    }
    return textStyle?.itemTextStyle ??
        const TextStyle(
          color: DefaultStyle.black,
          fontWeight: FontWeight.normal,
        );
  }
}
