import 'package:flutter/widgets.dart';

import '../default_style.dart';

/// A row that can be tapped and, when [hasKeyboard] is true, focused and
/// activated with the keyboard.
class Tappable extends StatefulWidget {
  /// Null when the row is disabled.
  final VoidCallback? onTap;
  final bool hasKeyboard;
  final FocusNode? focusNode;
  final Color? focusColor;
  final bool? isSelected;
  final bool? isExpanded;
  final Widget Function(BuildContext context, bool isFocused) builder;

  const Tappable({
    super.key,
    required this.onTap,
    required this.hasKeyboard,
    required this.builder,
    this.focusNode,
    this.focusColor,
    this.isSelected,
    this.isExpanded,
  });

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final row = Semantics(
      button: true,
      enabled: onTap == null ? false : null,
      selected: widget.isSelected,
      expanded: widget.isExpanded,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: widget.builder(context, _isFocused),
      ),
    );
    if (!widget.hasKeyboard) return row;

    return FocusableActionDetector(
      enabled: onTap != null,
      focusNode: widget.focusNode,
      mouseCursor:
          onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onShowFocusHighlight: (isFocused) =>
          setState(() => _isFocused = isFocused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => onTap?.call(),
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) => onTap?.call(),
        ),
      },
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: _isFocused
              ? Border.all(
                  color: widget.focusColor ?? DefaultStyle.blue,
                  width: 2,
                )
              : null,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        child: row,
      ),
    );
  }
}
