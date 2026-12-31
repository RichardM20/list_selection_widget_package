## 2.0.0

This version only removes what 1.x marked as deprecated. If your app has no deprecation warnings from this package, no code changes are needed. See [Migrating to 2.0.0](https://pub.dev/packages/list_selection_widget#migrating-to-200).

### Removed

| Removed | Use instead |
| --- | --- |
| `ListSelectionWidget(...)` | `ListSelectionWidget.single(...)` or `ListSelectionWidget.multi(...)` |
| `IconStyleData.collapsedIconColor` | `titleIconExpandedColor` (the old name was swapped) |
| `IconStyleData.expandedIconColor` | `titleIconCollapsedColor` (the old name was swapped) |
| `IconStyleData.tailingIcon` | `trailingIcon` |
| The re-export of `package:flutter/material.dart` and `dart:async` | Import them directly |

### Changed

- `list_selection_widget.dart` works in apps that use `package:material_ui`.
- `ListSelectionWidget.single` and `ListSelectionWidget.multi` can be `const`.

### Deprecated

- `list_selection_widget_core.dart`. It is now the same as `list_selection_widget.dart`, and will be removed in 3.0.0.

## 1.3.0

Everything in this version is optional. Existing code and the default look do not change.

### Added

- `ListSelectionFormField` and `MultiListSelectionFormField`, with `validator`, `onSaved`, `autovalidateMode` and reset inside a `Form`.
- `openMode: ListOpenMode.overlay`, which opens the list over the page, so what is below stays in its place, and `overlayDecoration`. The default is still `ListOpenMode.inline`.
- `search`, with an optional custom filter, field and empty content.
- `SelectionItem.enabled`, and `enabled` for the whole widget.
- `SelectionItem.description`, `leading` and `trailing`, for example for an icon or a price.
- `maxSelections` and `selectAll` in `ListSelectionWidget.multi`.
- `headerBuilder`, which returns a widget for the title row, such as chips or a counter.
- `itemStateBuilder`, like `itemBuilder` but it also knows whether the item is disabled or focused.
- `IconStyleData.selectedIcon` and `unselectedIcon` ([#4](https://github.com/RichardM20/list_selection_widget_package/issues/4)), and `mark`, to show a check, a radio button or a checkbox instead of the arrow.
- `ListSelectionController`, to open, close and clear the list from code, and `onCleared` in `ListSelectionWidget.single`.
- `ListSelectionTheme`, to set the style once for the whole app, and `ListSelectionThemeData.fromColors`, to use the colors of the app.
- `keyboardNavigation`. It is on by default only in the new form fields, because it adds a stop to the Tab order.
- `lazyRows`, to build only the visible rows of a long list.

### Fixed

- When several items have the same value, `ListSelectionWidget.multi` adds one of them to the title and to `onMultiItemsSelected`, not all of them.

## 1.2.0

No code changes are needed to upgrade. Deprecated names keep working until 2.0.0.

### Added

- `list_selection_widget_core.dart`, an entry point that does not re-export Material. Use it if your app already migrated to `package:material_ui`, so that names do not clash.
- `allowReselect` in `ListSelectionWidget.single`. When true, tapping the item that is already selected calls `onSingleItemSelected` again and applies `autoCollapsed` ([#10](https://github.com/RichardM20/list_selection_widget_package/issues/10)).
- `IconStyleData.titleIconCollapsedColor` and `IconStyleData.titleIconExpandedColor`.
- Screen readers now announce the title as an expandable button, and which items are selected.

### Fixed

- The whole title row responds to taps, including the space around the icon ([#11](https://github.com/RichardM20/list_selection_widget_package/issues/11)). Item rows do too.
- `IconStyleData.tailingIcon` works again. Version 1.1.0 removed it, which broke apps coming from 1.0.x.
- An item whose value is `null` can be selected when nothing is selected.
- A `maxHeight` below 10% of the screen height no longer throws.
- If you never pass a selection, the chosen items are kept when the parent rebuilds with a new list of equal options. Since 1.1.0 they were cleared.
- Changing the `multiSelectValues` list in place and rebuilding now updates the widget.
- In right-to-left text, the title icon points down when the list is open, and the gap between the item icon and its label is on the correct side.
- In a dark theme, the selected item can be read on the default white box. So can any text style without a color.
- Keyboard focus no longer reaches controls inside the rows of a closed list.

### Changed

- The selection logic is separate from the widgets, which now depend only on `package:flutter/widgets.dart`. The default look is the same.
- Rewrote the README and documented the public API.

### Deprecated

| Deprecated | Use instead |
| --- | --- |
| `IconStyleData.collapsedIconColor` | `titleIconExpandedColor` (the old name was swapped) |
| `IconStyleData.expandedIconColor` | `titleIconCollapsedColor` (the old name was swapped) |
| `IconStyleData.tailingIcon` | `trailingIcon` |

The re-export of `package:flutter/material.dart` and `dart:async` in `list_selection_widget.dart` is also deprecated. A file that gets Material only through this package shows a warning in the editor. Add `import 'package:flutter/material.dart';` to it.

## 1.1.1

- Reorganized the tests and added example screens for every parameter. No changes to the widget.

## 1.1.0

# Features

- Add `IconStyleData.trailingIcon` as the title icon customization option.
- Add `animationDuration` to customize list expansion and title icon rotation timing.
- Add optional `autoCollapsed` behavior to collapse the list after selecting an item.
- Add `initiallyExpanded` to render the list opened on first build.
- Add `onExpansionChanged` to listen to open and close changes.
- Add `selectedTitleBuilder` to customize the collapsed title text.
- Add `itemBuilder` to customize item row content while keeping the built-in selection behavior.

# Fixes

- Deprecate the generic `ListSelectionWidget` constructor in favor of `ListSelectionWidget.single` and `ListSelectionWidget.multi`.
- Remove the misspelled `IconStyleData.tailingIcon` parameter.
- Keep selected values synchronized when `selectedValue`, `multiSelectValues`, or `listItems` change after the first build.
- Restore the list expansion animation to fade vertically instead of sliding from the side.
- Remove internal dynamic selection passing and unused expansion provider code.
- Fix initial single selection so `selectedValue` is matched by value instead of defaulting to the first item.
- Update Flutter package constraints and lint dependency for recent Flutter versions.

## 1.0.1

- added icon personalization:
  - Now it will be possible to integrate a custom icon for both the title and the selection ones.

## 1.0.0

- added factories
- code optimization
- class models for added styles

## 0.0.1

## 0.0.2

Compatibility and repository details added
