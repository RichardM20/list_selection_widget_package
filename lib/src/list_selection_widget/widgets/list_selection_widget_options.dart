import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../default_style.dart';

/// The scrollable area that holds the item rows.
class ListSelectionWidgetOptions extends StatelessWidget {
  final double? maxHeight;

  /// Whether to build only the rows that are visible.
  final bool isLazy;

  /// Whether the list floats over the page.
  final bool isFloating;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  const ListSelectionWidgetOptions({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.isLazy,
    required this.isFloating,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = this.maxHeight ??
        (isLazy || isFloating ? DefaultStyle.limitedHeight : double.infinity);
    final minHeight =
        isFloating ? 0.0 : MediaQuery.sizeOf(context).height * 0.1;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.min(minHeight, maxHeight),
        maxHeight: maxHeight,
      ),
      child: isLazy ? _buildLazyList() : _buildFullList(context),
    );
  }

  Widget _buildLazyList() {
    return ListView.builder(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }

  Widget _buildFullList(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < itemCount; i++) itemBuilder(context, i),
        ],
      ),
    );
  }
}
