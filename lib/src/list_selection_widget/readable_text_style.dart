import 'package:flutter/widgets.dart';

import 'default_style.dart';

/// Returns [style] with a color that can be read on the default white box.
///
/// A style without a color takes the one of the surrounding text, which is
/// light in a dark theme. Only a color that is almost invisible on white is
/// replaced, so a color that the app chose is kept.
TextStyle readableOnDefaultBox(BuildContext context, TextStyle style) {
  if (!style.inherit || style.color != null || style.foreground != null) {
    return style;
  }
  final inherited = DefaultTextStyle.of(context).style;
  final color = inherited.color;
  if (inherited.foreground != null ||
      color == null ||
      _contrastWithWhite(color) >= _minimumContrast) {
    return style;
  }
  return style.copyWith(color: DefaultStyle.black);
}

const double _minimumContrast = 2;

/// The contrast ratio that WCAG defines, from 1 (white) to 21 (black).
double _contrastWithWhite(Color color) =>
    1.05 / (color.computeLuminance() + 0.05);
