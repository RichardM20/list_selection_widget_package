import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Calls [onDismiss] on a tap outside, on Escape and on the back button.
///
/// A drag outside does not count, so the page can be scrolled.
class DismissScope extends StatefulWidget {
  final bool isActive;

  /// Links this widget with the [TapRegion]s that are not outside.
  final Object groupId;
  final VoidCallback onDismiss;
  final Widget child;

  const DismissScope({
    super.key,
    required this.isActive,
    required this.groupId,
    required this.onDismiss,
    required this.child,
  });

  @override
  State<DismissScope> createState() => _DismissScopeState();
}

class _DismissScopeState extends State<DismissScope> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (!widget.isActive ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_isRouteOnTop) {
      return false;
    }
    widget.onDismiss();
    return true;
  }

  /// Whether the key is for this page, and not for a dialog above it.
  bool get _isRouteOnTop => ModalRoute.of(context)?.isCurrent ?? true;

  void _onPointerDownOutside(PointerDownEvent down) {
    final router = GestureBinding.instance.pointerRouter;
    void onPointer(PointerEvent event) {
      if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
      router.removeRoute(down.pointer, onPointer);
      final distance = (event.position - down.position).distance;
      final isTap = event is PointerUpEvent && distance < kTouchSlop;
      if (isTap && mounted && widget.isActive) widget.onDismiss();
    }

    router.addRoute(down.pointer, onPointer);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.isActive,
      // The replacement does not exist in the oldest supported Flutter.
      // ignore: deprecated_member_use
      onPopInvoked: (didPop) {
        if (!didPop && widget.isActive) widget.onDismiss();
      },
      child: TapRegion(
        groupId: widget.groupId,
        onTapOutside: widget.isActive ? _onPointerDownOutside : null,
        child: widget.child,
      ),
    );
  }
}
