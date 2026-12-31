import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The scrollable area that holds the item rows.
class ListSelectionWidgetOptions extends StatelessWidget {
  final double? maxHeight;
  final List<Widget> children;

  const ListSelectionWidgetOptions({
    super.key,
    required this.children,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = this.maxHeight ?? double.infinity;
    final minHeight = MediaQuery.sizeOf(context).height * 0.1;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.min(minHeight, maxHeight),
        maxHeight: maxHeight,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: children,
        ),
      ),
    );
  }
}
