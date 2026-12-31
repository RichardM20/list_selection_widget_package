import 'package:flutter/widgets.dart';

import '../../model/models.dart';
import '../default_style.dart';
import '../readable_text_style.dart';
import 'icon.dart';

/// The title row. It shows whether the list is open and reports taps.
class ListSelectionWidgetTitleContent extends StatelessWidget {
  final String title;
  final bool isExpanded;
  final Duration animationDuration;
  final VoidCallback onTap;

  /// Whether the widget has its default white box behind it.
  final bool hasDefaultDecoration;
  final EdgeInsets? padding;
  final IconStyleData? iconStyle;
  final TextStyle? titleStyle;

  const ListSelectionWidgetTitleContent({
    super.key,
    required this.title,
    required this.isExpanded,
    required this.animationDuration,
    required this.onTap,
    required this.hasDefaultDecoration,
    this.padding,
    this.iconStyle,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final style = titleStyle ?? const TextStyle(color: DefaultStyle.black);

    return Semantics(
      button: true,
      expanded: isExpanded,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: hasDefaultDecoration
                      ? readableOnDefaultBox(context, style)
                      : style,
                ),
              ),
              const SizedBox(width: 24),
              _buildIcon(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final icon = IconContent(icon: iconStyle?.trailingIcon, color: _iconColor);
    final style = iconStyle;
    if (style != null && style.allowDefaultRotation != true) return icon;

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
