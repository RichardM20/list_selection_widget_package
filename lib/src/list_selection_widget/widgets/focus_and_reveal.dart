import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/widgets.dart';

/// Focuses [node] and scrolls to it.
///
/// Unlike [Scrollable.ensureVisible], it ignores the scroll views of the page
/// when the node is in a list that floats over them.
void focusAndReveal(
  FocusNode node, {
  ScrollPositionAlignmentPolicy? alignmentPolicy,
  double? alignment,
  Duration? duration,
  Curve? curve,
}) {
  node.requestFocus();
  final context = node.context;
  final target = context?.findRenderObject();
  if (context == null || target == null) return;

  RenderObject inner = target;
  var scrollable = Scrollable.maybeOf(context);
  while (scrollable != null && RenderAbstractViewport.maybeOf(inner) != null) {
    scrollable.position.ensureVisible(
      inner,
      alignment: alignment ?? 1,
      alignmentPolicy:
          alignmentPolicy ?? ScrollPositionAlignmentPolicy.explicit,
      duration: duration ?? Duration.zero,
      curve: curve ?? Curves.ease,
      targetRenderObject: identical(inner, target) ? null : target,
    );
    final outer = scrollable.context.findRenderObject();
    if (outer == null) return;
    inner = outer;
    scrollable = Scrollable.maybeOf(scrollable.context);
  }
}
