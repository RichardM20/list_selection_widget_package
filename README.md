# list_selection_widget

Choosing an option in a form often opens a menu or a dialog that covers the rest
of the form. This package opens the options inside the page instead, so people
keep the context. It validates with your `Form`, searches long lists and lets you
build every part yourself.

![A checkout form that validates two lists, with prices, a disabled option and a limit](https://raw.githubusercontent.com/RichardM20/list_selection_widget_package/main/screenshots/form.gif)

This is the [checkout screen](https://github.com/RichardM20/list_selection_widget_package/blob/main/example/lib/checkout_form_screen.dart)
of the example app.

## Contents

- [Install](#install)
- [In a form](#in-a-form)
- [Without a form](#without-a-form)
- [Over the page](#over-the-page)
- [Options with more than text](#options-with-more-than-text)
- [Search](#search)
- [Limits and select all](#limits-and-select-all)
- [Your own title and rows](#your-own-title-and-rows)
- [Style](#style)
- [Open, close and clear from code](#open-close-and-clear-from-code)
- [Keyboard](#keyboard)
- [Long lists](#long-lists)
- [Small and large screens](#small-and-large-screens)
- [Parameters](#parameters)
- [Migrating to 2.0.0](#migrating-to-200)

## Install

```sh
flutter pub add list_selection_widget
```

```dart
import 'package:list_selection_widget/list_selection_widget.dart';
```

It works with `package:flutter/material.dart` and with `package:material_ui`.

## In a form

`ListSelectionFormField` selects one option and `MultiListSelectionFormField`
selects several. The form validates, saves and resets them with its other fields.

```dart
Form(
  key: formKey,
  child: Column(
    children: [
      ListSelectionFormField<String>(
        hintText: 'Shipping method',
        listItems: const [
          SelectionItem(value: 'standard', label: 'Standard'),
          SelectionItem(value: 'express', label: 'Express'),
        ],
        validator: (item) => item == null ? 'Choose a shipping method' : null,
        onSaved: (item) => order.shipping = item!.value,
      ),
      FilledButton(
        onPressed: () {
          if (formKey.currentState!.validate()) formKey.currentState!.save();
        },
        child: const Text('Place order'),
      ),
    ],
  ),
)
```

## Without a form

Each option is a `SelectionItem` with a `value` that identifies it and a `label`
to show. Items are matched by `value`.

```dart
ListSelectionWidget<String>.single(
  hintText: 'Select an option',
  listItems: items,
  selectedValue: selectedItem,
  onSingleItemSelected: (item) => setState(() => selectedItem = item),
)
```

```dart
ListSelectionWidget<String>.multi(
  hintText: 'Select several options',
  listItems: items,
  multiSelectValues: selectedItems,
  onMultiItemsSelected: (items) => setState(() => selectedItems = items),
)
```

The list that `onMultiItemsSelected` receives cannot be modified. Copy it with
`List.of(items)` if you need to change it.

## Over the page

By default the list opens inside the page and pushes down what is below. To open
it over the page instead, so nothing moves:

```dart
openMode: ListOpenMode.overlay,
```

![A list that opens over three inputs without moving them](https://raw.githubusercontent.com/RichardM20/list_selection_widget_package/main/screenshots/overlay.gif)

- It opens above when there is no room below, and its height adapts to the space
  that the keyboard leaves.
- It follows the field when the page scrolls, rotates or changes its width.
- Where there is no room on either side, such as a phone in landscape with the
  keyboard open, it covers the field.
- A tap outside, Escape or the back button closes it.
- Its rows are at most 320 pixels high unless you set `maxHeight`.

The floating list has the `decoration` of the field with a solid color and a
shadow. Change it with `overlayDecoration`. To use this mode in the whole app, set
`openMode` in the theme.

## Options with more than text

```dart
const SelectionItem(
  value: 'express',
  label: 'Express',
  description: 'Tomorrow before noon',
  leading: Icon(Icons.local_shipping_outlined),
  trailing: Text('9.99'),
)
```

Set `enabled: false` to show an option that cannot be chosen.

## Search

```dart
search: const SelectionSearch(hintText: 'Search products'),
```

By default an option matches when its label or its description contains the text,
ignoring case. Pass a `filter` for other rules, such as ignoring accents:

```dart
search: SelectionSearch(
  filter: (item, query) =>
      removeAccents(item.label).contains(removeAccents(query)),
),
```

The built-in field has no paste menu. If you need one, use the field of your
design system:

```dart
search: SelectionSearch(
  fieldBuilder: (context, controller) => TextField(controller: controller),
),
```

## Limits and select all

Both are for multiple selection. When the limit is reached, the other options are
disabled until one is removed. The select all row acts on the enabled options that
match the search.

```dart
maxSelections: 3,
selectAll: const SelectAllOption(),
```

## Your own title and rows

`headerBuilder` returns the widget of the title row. A tap on it still opens the
list.

```dart
headerBuilder: (context, state) => state.selectedItems.isEmpty
    ? const Text('Choose tags')
    : Wrap(
        spacing: 8,
        children: [
          for (final item in state.selectedItems) Chip(label: Text(item.label)),
        ],
      ),
```

`itemStateBuilder` builds each row and knows its full state. The package still
handles taps, `itemPadding`, `itemMargin` and `hideLines`.

```dart
itemStateBuilder: (context, state) => Text(
  state.item.label,
  style: TextStyle(
    color: state.isEnabled ? Colors.black : Colors.grey,
    fontWeight: state.isSelected ? FontWeight.bold : FontWeight.normal,
  ),
),
```

If you only need to change the title text, use `selectedTitleBuilder`. If a row
does not depend on being disabled or focused, use `itemBuilder`.

## Style

Set it once for the whole app with a theme. `fromColors` takes the colors of your
app, so it follows light and dark mode:

```dart
MaterialApp(
  builder: (context, child) {
    final colors = Theme.of(context).colorScheme;
    return ListSelectionTheme(
      data: ListSelectionThemeData.fromColors(
        surface: colors.surface,
        onSurface: colors.onSurface,
        primary: colors.primary,
        outline: colors.outlineVariant,
        error: colors.error,
        mark: SelectionMark.check,
      ),
      child: child!,
    );
  },
)
```

Each list can change any part of it:

| Parameter | What it changes |
| --- | --- |
| `decoration` | The box around the list |
| `iconStyle` | Colors, `mark` (`arrow`, `check`, `radio`, `checkbox` or `none`), `selectedIcon`, `unselectedIcon`, `trailingIcon` and its rotation |
| `textStyle` | Title, item, selected item, description, search and error |
| `paddingData` | Content, title, and item padding and margin |
| `hideLines` | The lines between items |

## Open, close and clear from code

```dart
final controller = ListSelectionController<String>();

// Pass it to the widget with `controller: controller`, then:
controller.open();
controller.close();
controller.clear();
```

In single selection, `clear` calls `onCleared`. Set your own selected value to
null there. Dispose the controller in the `dispose` method of your state.

## Keyboard

Tab reaches the list, Enter or Space opens it and selects, the arrows move and
Escape closes it. This is on in the form fields. In `ListSelectionWidget`, turn it
on with `keyboardNavigation: true`, or for every list with
`ListSelectionThemeData.keyboardNavigation`.

## Long lists

By default every row is built, which suits up to a few hundred options. With
`lazyRows: true` only the visible rows are built. The list is then at most 320
pixels high unless you set `maxHeight`, and it cannot be inside a parent that asks
for its intrinsic size, such as `AlertDialog`, unless it opens
[over the page](#over-the-page).

## Small and large screens

Long labels wrap, and with a large text size `trailing` goes below the label. The
list is as wide as the space it gets, so give it a limit on a tablet or a desktop:

```dart
Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: list,
  ),
)
```

## Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| `autoCollapsed` | `false`, or `true` in `ListSelectionFormField` | Closes the list after a selection. |
| `initiallyExpanded` | `false` | Shows the list open at first. |
| `onExpansionChanged` | none | Called when the list opens or closes. |
| `animationDuration` | 200 ms | How long the list takes to open or close. |
| `maxHeight` | no limit | Maximum height of the rows, which then scroll. |
| `enabled` | `true` | Whether the list can be used. |
| `allowReselect` | `false` | Only in `ListSelectionWidget.single`. A tap on the selected item counts as a new selection. |

The [API reference](https://pub.dev/documentation/list_selection_widget/latest/)
describes every parameter.

## Migrating to 2.0.0

Version 2.0.0 removes what 1.x marks as deprecated. The rest of the API and the
default look are the same.

1. Update to the latest 1.x and fix every deprecation warning that the editor or
   `flutter analyze` shows for this package. Your app keeps working meanwhile.
2. Update to 2.0.0. If there were no warnings left, there is nothing else to do.

| Removed | Use instead |
| --- | --- |
| `ListSelectionWidget(isMultiSelection: false, ...)` | `ListSelectionWidget.single(...)` |
| `ListSelectionWidget(isMultiSelection: true, ...)` | `ListSelectionWidget.multi(...)` |
| `IconStyleData.collapsedIconColor` | `IconStyleData.titleIconExpandedColor` |
| `IconStyleData.expandedIconColor` | `IconStyleData.titleIconCollapsedColor` |
| `IconStyleData.tailingIcon` | `IconStyleData.trailingIcon` |
| Material and `dart:async` through this package | `import 'package:flutter/material.dart';` and `import 'dart:async';` |

The two old color names were swapped: `collapsedIconColor` colored the icon while
the list was open. Follow the table and your colors stay the same.

`ListSelectionWidget.single` requires `selectedValue`, and
`ListSelectionWidget.multi` requires `multiSelectValues`. If you did not pass a
selection, pass `null` or `const []`.

```dart
// Before
ListSelectionWidget<int>(
  isMultiSelection: false,
  hintText: 'Size',
  listItems: sizes,
  onSingleItemSelected: onSize,
  iconStyle: const IconStyleData(collapsedIconColor: Colors.teal),
)

// After
ListSelectionWidget<int>.single(
  hintText: 'Size',
  listItems: sizes,
  selectedValue: null,
  onSingleItemSelected: onSize,
  iconStyle: const IconStyleData(titleIconExpandedColor: Colors.teal),
)
```

If you import `list_selection_widget_core.dart`, change it to
`list_selection_widget.dart`. Both are the same now, and the first one will be
removed in 3.0.0.

## Contributing

Report problems and suggest changes in the
[issue tracker](https://github.com/RichardM20/list_selection_widget_package/issues).
