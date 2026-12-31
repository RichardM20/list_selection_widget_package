import 'package:flutter/widgets.dart';

import '../default_style.dart';
import '../list_style.dart';

const _shadow = [
  BoxShadow(blurRadius: 16, offset: Offset(0, 6), color: Color(0x33000000)),
  BoxShadow(blurRadius: 3, offset: Offset(0, 1), color: Color(0x29000000)),
];

/// The decoration of a floating list.
///
/// Unless the app sets one, it is the decoration of the field with a solid
/// color and a shadow, so that what is behind does not show through.
Decoration overlayDecorationOf(BuildContext context, ListStyle style) {
  final own = style.overlayDecoration;
  if (own != null) return own;

  final field = style.decoration;
  if (field == null) {
    return const BoxDecoration(
      color: DefaultStyle.white,
      borderRadius: BorderRadius.all(Radius.circular(4)),
      boxShadow: _shadow,
    );
  }
  if (field is! BoxDecoration) return field;

  // A light text needs a dark background.
  final text = DefaultTextStyle.of(context).style.color;
  final isDark = text != null && text.computeLuminance() > 0.5;
  final backdrop = isDark ? DefaultStyle.darkSurface : DefaultStyle.white;
  final color = field.color;
  return field.copyWith(
    color: color == null ? backdrop : Color.alphaBlend(color, backdrop),
    boxShadow: _shadow,
  );
}
