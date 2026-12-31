import 'package:flutter/widgets.dart';

import '../../model/models.dart';
import '../default_style.dart';
import '../list_style.dart';
import 'icon.dart';
import 'tappable.dart';

/// The title row. It shows the selection and reports taps.
class ListSelectionWidgetTitleContent<T> extends StatelessWidget {
  final String title;
  final List<SelectionItem<T>> selectedItems;
  final bool isExpanded;
  final bool isEnabled;
  final Duration animationDuration;
  final VoidCallback onTap;
  final ListStyle style;
  final FocusNode focusNode;
  final SelectionHeaderBuilder<T>? headerBuilder;

  const ListSelectionWidgetTitleContent({
    super.key,
    required this.title,
    required this.selectedItems,
    required this.isExpanded,
    required this.isEnabled,
    required this.animationDuration,
    required this.onTap,
    required this.style,
    required this.focusNode,
    this.headerBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: isEnabled ? onTap : null,
      hasKeyboard: style.hasKeyboard,
      focusNode: focusNode,
      focusColor: style.focusColor,
      isExpanded: isExpanded,
      builder: (context, isFocused) => Padding(
        padding: style.paddingData?.titlePadding ?? const EdgeInsets.all(4),
        child: _buildContent(context, isFocused),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isFocused) {
    final builder = headerBuilder;
    if (builder != null) {
      return builder(
        context,
        SelectionHeaderState(
          selectedItems: selectedItems,
          isExpanded: isExpanded,
          isEnabled: isEnabled,
          isFocused: isFocused,
        ),
      );
    }
    final content = Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: style.readable(
              context,
              style.textStyle?.titleStyle ??
                  const TextStyle(color: DefaultStyle.black),
            ),
          ),
        ),
        const SizedBox(width: 24),
        _buildIcon(context),
      ],
    );
    if (isEnabled) return content;
    return Opacity(opacity: DefaultStyle.disabledOpacity, child: content);
  }

  Widget _buildIcon(BuildContext context) {
    final iconStyle = style.iconStyle;
    final icon = IconContent(icon: iconStyle?.trailingIcon, color: _iconColor);
    if (iconStyle != null && iconStyle.allowDefaultRotation != true) {
      return icon;
    }

    // The arrow is mirrored in right-to-left text, so it turns the other way to
    // point down.
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedRotation(
      turns: isExpanded ? (isRtl ? -0.25 : 0.25) : 0,
      duration: animationDuration,
      child: icon,
    );
  }

  /// The deprecated color names are swapped, see [IconStyleData].
  Color get _iconColor {
    final iconStyle = style.iconStyle;
    if (isExpanded) {
      return iconStyle?.titleIconExpandedColor ??
          iconStyle?.collapsedIconColor ??
          DefaultStyle.blue;
    }
    return iconStyle?.titleIconCollapsedColor ??
        iconStyle?.expandedIconColor ??
        DefaultStyle.grey;
  }
}
