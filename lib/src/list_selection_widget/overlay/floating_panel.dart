import 'package:flutter/widgets.dart';

import 'dismiss_scope.dart';
import 'overlay_placement.dart';

/// Shows [panel] floating next to [child], over the rest of the page.
///
/// The panel follows [child] when the page scrolls, and keeps clear of the
/// edges of the screen and of the on-screen keyboard.
class FloatingPanel extends StatefulWidget {
  final bool isOpen;
  final Duration duration;
  final VoidCallback onDismiss;
  final Widget panel;
  final Widget child;

  const FloatingPanel({
    super.key,
    required this.isOpen,
    required this.duration,
    required this.onDismiss,
    required this.panel,
    required this.child,
  });

  @override
  State<FloatingPanel> createState() => _FloatingPanelState();
}

class _FloatingPanelState extends State<FloatingPanel>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  late final AnimationController _animation;
  List<ScrollPosition> _scrollPositions = const [];
  OverlayPlacement? _placement;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _animation = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: widget.isOpen ? 1 : 0,
    )..addStatusListener(_onAnimationStatus);
    // The portal stays on. It is empty while the panel is closed.
    _portal.show();
    if (widget.isOpen) _afterLayout(_startFollowing);
  }

  @override
  void didUpdateWidget(FloatingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _animation.duration = widget.duration;
    if (oldWidget.isOpen == widget.isOpen) {
      // The field may have a new size, for example with more chips.
      if (widget.isOpen) _afterLayout(_updatePlacement);
    } else if (widget.isOpen) {
      _animation.forward();
      _afterLayout(_startFollowing);
    } else {
      _stopFollowing();
      _animation.reverse();
    }
  }

  @override
  void dispose() {
    _stopFollowing();
    WidgetsBinding.instance.removeObserver(this);
    _animation.dispose();
    super.dispose();
  }

  /// The keyboard opened or the window changed its size.
  @override
  void didChangeMetrics() {
    if (widget.isOpen) _afterLayout(_revealField);
  }

  void _afterLayout(VoidCallback action) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && widget.isOpen) action();
      })
      ..ensureVisualUpdate();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) {
      setState(() => _placement = null);
    }
  }

  void _startFollowing() {
    _stopFollowing();
    _scrollPositions = [
      for (var scrollable = Scrollable.maybeOf(context);
          scrollable != null;
          scrollable = Scrollable.maybeOf(scrollable.context))
        scrollable.position,
    ];
    for (final position in _scrollPositions) {
      position.addListener(_onScroll);
    }
    _updatePlacement();
  }

  void _stopFollowing() {
    for (final position in _scrollPositions) {
      position.removeListener(_onScroll);
    }
    _scrollPositions = const [];
  }

  /// The space for the field changed, for example because a side bar opened.
  bool _onFieldSizeChanged(SizeChangedLayoutNotification notification) {
    if (widget.isOpen) _afterLayout(_updatePlacement);
    return false;
  }

  void _onScroll() => _afterLayout(() {
        if (_isFieldScrolledAway) {
          widget.onDismiss();
        } else {
          _updatePlacement();
        }
      });

  bool get _isFieldScrolledAway {
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (viewport is! RenderBox) return false;
    final field = context.findRenderObject()! as RenderBox;
    final position = field.localToGlobal(Offset.zero, ancestor: viewport);
    return !(position & field.size).overlaps(Offset.zero & viewport.size);
  }

  void _revealField() {
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    _afterLayout(_updatePlacement);
  }

  void _updatePlacement() {
    final overlay = Overlay.of(context).context.findRenderObject();
    final field = context.findRenderObject();
    if (overlay is! RenderBox || field is! RenderBox) return;

    final position = field.localToGlobal(Offset.zero, ancestor: overlay);
    final placement = OverlayPlacement.around(
      position & field.size,
      free: _freeArea(overlay),
    );
    if (placement != _placement) setState(() => _placement = placement);
  }

  /// The part of [overlay] that no system bar or keyboard covers.
  ///
  /// It reads the view, because a `Scaffold` hides these values from its body.
  Rect _freeArea(RenderBox overlay) {
    final view = View.of(context);
    final screen = Offset.zero & view.physicalSize / view.devicePixelRatio;
    final covered = EdgeInsets.fromViewPadding(
      view.padding,
      view.devicePixelRatio,
    );
    final keyboard = EdgeInsets.fromViewPadding(
      view.viewInsets,
      view.devicePixelRatio,
    );
    final visible = (covered + keyboard).deflateRect(screen);
    return (Offset.zero & overlay.size)
        .intersect(visible.shift(-overlay.localToGlobal(Offset.zero)));
  }

  @override
  Widget build(BuildContext context) {
    return DismissScope(
      isActive: widget.isOpen,
      groupId: this,
      onDismiss: widget.onDismiss,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (_) => _buildPanel(),
        child: NotificationListener<SizeChangedLayoutNotification>(
          onNotification: _onFieldSizeChanged,
          child: SizeChangedLayoutNotifier(
            child: CompositedTransformTarget(link: _link, child: widget.child),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel() {
    final placement = _placement;
    if (placement == null) return const SizedBox.shrink();

    final isBelow = placement.isBelow;
    return Positioned(
      left: 0,
      top: 0,
      width: placement.width,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: isBelow ? Alignment.bottomLeft : Alignment.topLeft,
        followerAnchor: isBelow ? Alignment.topLeft : Alignment.bottomLeft,
        offset: Offset(
          0,
          isBelow
              ? OverlayPlacement.gap
              : placement.shift - OverlayPlacement.gap,
        ),
        child: TapRegion(
          groupId: this,
          child: FadeTransition(
            opacity: _animation,
            child: ExcludeFocus(
              excluding: !widget.isOpen,
              child: IgnorePointer(
                ignoring: !widget.isOpen,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: placement.maxHeight),
                  child: widget.panel,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
