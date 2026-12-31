import 'package:flutter/widgets.dart';

import '../default_style.dart';

/// Shows [icon], or the default arrow in [color] when there is none.
class IconContent extends StatelessWidget {
  final Widget? icon;
  final Color color;

  const IconContent({super.key, required this.color, this.icon});

  @override
  Widget build(BuildContext context) =>
      icon ?? Icon(DefaultStyle.arrow, size: 14, color: color);
}
