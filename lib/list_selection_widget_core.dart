/// The same API as `list_selection_widget.dart`, without re-exporting Material.
///
/// It depends only on `package:flutter/widgets.dart`, so it works in apps that
/// use `package:flutter/material.dart` and in apps that already migrated to
/// `package:material_ui`.
library;

export 'src/controller/list_selection_controller.dart'
    show ListSelectionController;
export 'src/form/list_selection_form_field.dart';
export 'src/list_selection_widget/list_selection_widget.dart';
export 'src/model/models.dart';
export 'src/model/selection_search.dart';
export 'src/theme/list_selection_theme.dart';
