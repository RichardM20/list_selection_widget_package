import 'package:flutter/widgets.dart';

/// Default colors and icon of the widget.
///
/// They have the same values as the Material constants that the package used
/// before, but they do not tie the package to a specific Material library.
abstract final class DefaultStyle {
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color blue = Color(0xFF2196F3);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey300 = Color(0xFFE0E0E0);

  /// Grey 400 at 60% opacity.
  static const Color shadow = Color(0x99BDBDBD);

  /// `Icons.arrow_forward_ios_rounded`.
  static const IconData arrow = IconData(
    0xf579,
    fontFamily: 'MaterialIcons',
    matchTextDirection: true,
  );
}
