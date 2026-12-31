import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Scrolls [child] as a whole when there is too little height for its parts,
/// for example over the keyboard of a phone in landscape.
///
/// With enough height it does nothing. The tree is the same in both cases, so
/// the search field keeps its focus when the keyboard opens.
class ShortSpaceScroll extends StatelessWidget {
  /// The height for a search field, a row above the items and some items.
  static const double _minHeight = 180;

  final Widget child;

  const ShortSpaceScroll({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final minHeight = MediaQuery.textScalerOf(context).scale(_minHeight);
    return LayoutBuilder(
      builder: (_, constraints) => SingleChildScrollView(
        primary: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(minHeight, constraints.maxHeight),
          ),
          child: child,
        ),
      ),
    );
  }
}
