import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Where a floating list goes around its field.
@immutable
class OverlayPlacement {
  /// The space between the field and the list.
  static const double gap = 4;

  /// The space between the list and the edge of the free area.
  static const double margin = 8;

  /// The list goes below the field while it has at least this height there.
  static const double _comfortableHeight = 200;

  /// With less height than this on both sides, the list covers the field.
  static const double _minHeight = 120;

  /// Whether the list is below the field, and not above.
  final bool isBelow;

  /// The width of the field, which the list copies.
  final double width;

  /// The height that is free on that side.
  final double maxHeight;

  /// How far to move a list that is above the field: up when something covers
  /// the field, or down when the list has to cover it.
  final double shift;

  const OverlayPlacement._({
    required this.isBelow,
    required this.width,
    required this.maxHeight,
    required this.shift,
  });

  /// Places the list around [field] inside the [free] area, which leaves out
  /// the system bars and the on-screen keyboard.
  factory OverlayPlacement.around(Rect field, {required Rect free}) {
    final below = free.bottom - field.bottom - gap - margin;
    final above = math.min(field.top, free.bottom) - free.top - gap - margin;
    if (math.max(below, above) < _minHeight) {
      return OverlayPlacement._(
        isBelow: false,
        width: field.width,
        maxHeight: (free.height - 2 * margin).clamp(0, _comfortableHeight),
        shift: free.bottom - margin + gap - field.top,
      );
    }
    final isBelow = below >= _comfortableHeight || below >= above;
    return OverlayPlacement._(
      isBelow: isBelow,
      width: field.width,
      maxHeight: math.max(0, isBelow ? below : above),
      shift: isBelow ? 0 : math.min(0, free.bottom - field.top),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OverlayPlacement &&
      other.isBelow == isBelow &&
      other.width == width &&
      other.maxHeight == maxHeight &&
      other.shift == shift;

  @override
  int get hashCode => Object.hash(isBelow, width, maxHeight, shift);
}
