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

  static const Color red = Color(0xFFB3261E);
  static const Color darkGrey = Color(0xFF616161);
  static const Color darkSurface = Color(0xFF1E1E1E);

  /// How visible a disabled row is.
  static const double disabledOpacity = 0.4;

  /// The height limit of a list that floats or only builds its visible rows.
  static const double limitedHeight = 320;

  /// `Icons.check_rounded`.
  static const IconData check = IconData(0xf636, fontFamily: 'MaterialIcons');

  /// `Icons.check_box_rounded`.
  static const IconData checkboxOn =
      IconData(0xf633, fontFamily: 'MaterialIcons');

  /// `Icons.check_box_outline_blank_rounded`.
  static const IconData checkboxOff =
      IconData(0xf632, fontFamily: 'MaterialIcons');

  /// `Icons.radio_button_checked_rounded`.
  static const IconData radioOn =
      IconData(0xf00d7, fontFamily: 'MaterialIcons');

  /// `Icons.radio_button_unchecked_rounded`.
  static const IconData radioOff =
      IconData(0xf00d8, fontFamily: 'MaterialIcons');

  /// `Icons.search_rounded`.
  static const IconData search = IconData(0xf013d, fontFamily: 'MaterialIcons');

  /// `Icons.arrow_forward_ios_rounded`.
  static const IconData arrow = IconData(
    0xf579,
    fontFamily: 'MaterialIcons',
    matchTextDirection: true,
  );
}
