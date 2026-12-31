import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_and_reveal.dart';

/// Moves the focus with the arrow keys and calls [onEscape].
class KeyboardScope extends StatelessWidget {
  /// Tab goes from the title to the rows, wherever the list opens.
  static final _tabOrder = WidgetOrderTraversalPolicy(
    requestFocusCallback: focusAndReveal,
  );

  /// Whether the keys are handled. Otherwise they reach the rest of the app.
  final bool isActive;

  /// The parent of every row that can have the focus.
  final FocusNode focusNode;

  /// The row that comes first, wherever it is on the screen.
  final FocusNode firstNode;
  final VoidCallback onEscape;
  final Widget child;

  const KeyboardScope({
    super.key,
    required this.isActive,
    required this.focusNode,
    required this.firstNode,
    required this.onEscape,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: isActive
          ? {
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  _moveFocus(1),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                  _moveFocus(-1),
              const SingleActivator(LogicalKeyboardKey.escape): onEscape,
            }
          : const {},
      child: Focus(
        focusNode: focusNode,
        canRequestFocus: false,
        skipTraversal: true,
        child: FocusTraversalGroup(policy: _tabOrder, child: child),
      ),
    );
  }

  void _moveFocus(int step) {
    final nodes = [
      for (final node in focusNode.traversalDescendants)
        if (node.context != null && node != firstNode) node,
    ]
      ..sort((a, b) => a.rect.top.compareTo(b.rect.top))
      ..insert(0, firstNode);
    final target = nodes.indexWhere((node) => node.hasPrimaryFocus) + step;
    if (target < 0 || target >= nodes.length) return;

    focusAndReveal(
      nodes[target],
      alignmentPolicy: step > 0
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }
}
