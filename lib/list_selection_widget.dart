/// A customizable dropdown list for single and multiple selection.
///
/// This entry point also re-exports `package:flutter/material.dart` and
/// `dart:async`, because apps already rely on it. That re-export is deprecated
/// and will be removed in 2.0.0, so import what you use from Material directly.
///
/// If your app uses `package:material_ui`, import
/// `package:list_selection_widget/list_selection_widget_core.dart` instead. It
/// has the same API without the re-exports, so names do not clash.
library;

@Deprecated(
  "Import 'dart:async' directly. This re-export will be removed in 2.0.0.",
)
export 'dart:async';

// Kept until 2.0.0 so that existing apps keep compiling.
// ignore: deprecated_member_use
@Deprecated(
  "Import 'package:flutter/material.dart' directly. This re-export will be "
  'removed in 2.0.0.',
)
export 'package:flutter/material.dart';

export 'list_selection_widget_core.dart';
