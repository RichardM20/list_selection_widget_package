# list_selection_widget

A dropdown list for Flutter to select one or several options. You can change its
colors, icons, text and spacing, or build the title and the rows yourself.

![list_selection_widget in use](https://github.com/RichardM20/list_selection_widget_package/assets/64317751/e50f4967-28de-46b5-af18-0d9254547c10)
![list_selection_widget example](https://github.com/RichardM20/list_selection_widget_package/assets/64317751/125fb90b-0006-4d0e-8bfb-e596b62dfc63)

## Contents

- [Install](#install)
- [Usage](#usage)
- [Parameters](#parameters)
- [Styling](#styling)
- [Custom title and rows](#custom-title-and-rows)
- [Migrating to 1.2.0](#migrating-to-120)
- [Full example](#full-example)

## Install

```sh
flutter pub add list_selection_widget
```

Choose the import that matches your app. Both have the same API.

| Your app uses | Import |
| --- | --- |
| `package:flutter/material.dart` | `package:list_selection_widget/list_selection_widget.dart` |
| `package:material_ui` | `package:list_selection_widget/list_selection_widget_core.dart` |

The first one still re-exports `package:flutter/material.dart`, which would clash
with the names in `material_ui`. That re-export is deprecated, so import Material
in each file that uses it.

## Usage

Each option is a `SelectionItem` with a `value` that identifies it and a `label`
to show. Items are matched by `value`.

Every item is built when the widget is built, so the widget fits lists of up to a
few hundred items.

### Single selection

```dart
ListSelectionWidget<String>.single(
  hintText: 'Select an option',
  listItems: const [
    SelectionItem(value: 'flutter', label: 'Flutter'),
    SelectionItem(value: 'swift', label: 'Swift'),
  ],
  selectedValue: selectedItem,
  onSingleItemSelected: (item) => setState(() => selectedItem = item),
)
```

### Multiple selection

```dart
ListSelectionWidget<String>.multi(
  hintText: 'Select several options',
  listItems: const [
    SelectionItem(value: 'flutter', label: 'Flutter'),
    SelectionItem(value: 'swift', label: 'Swift'),
  ],
  multiSelectValues: selectedItems,
  onMultiItemsSelected: (items) => setState(() => selectedItems = items),
)
```

The list that `onMultiItemsSelected` receives cannot be modified. Copy it with
`List.of(items)` if you need to change it.

## Parameters

Both constructors require `hintText` and `listItems`. These are optional:

| Parameter | Default | Description |
| --- | --- | --- |
| `autoCollapsed` | `false` | Closes the list after an item is tapped. |
| `allowReselect` | `false` | Only in `single`. A tap on the selected item calls `onSingleItemSelected` again and applies `autoCollapsed`. |
| `initiallyExpanded` | `false` | Shows the list open at first. |
| `onExpansionChanged` | none | Called with `true` when the list opens and `false` when it closes. |
| `animationDuration` | 200 ms | How long the list takes to open or close. |
| `maxHeight` | no limit | Maximum height of the open list, which then scrolls. |
| `hideLines` | `false` | Hides the lines between items. |
| `decoration` | white box | Decoration of the whole widget. |
| `iconStyle` | see below | Colors and icons, with `IconStyleData`. |
| `textStyle` | see below | Text styles, with `TextStyleData`. |
| `paddingData` | see below | Spacing, with `PaddingData`. |
| `selectedTitleBuilder` | labels joined by commas | Returns the title text. |
| `itemBuilder` | icon and label | Builds the content of each row. |

## Styling

```dart
ListSelectionWidget<String>.single(
  hintText: 'Select an option',
  listItems: items,
  selectedValue: selectedItem,
  onSingleItemSelected: (item) => setState(() => selectedItem = item),
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(10),
  ),
  iconStyle: const IconStyleData(
    titleIconCollapsedColor: Colors.white,
    titleIconExpandedColor: Colors.amber,
  ),
  textStyle: const TextStyleData(
    titleStyle: TextStyle(color: Colors.white),
    itemTextStyle: TextStyle(color: Colors.white),
  ),
  paddingData: const PaddingData(
    contentPadding: EdgeInsets.all(16),
  ),
  maxHeight: 200,
)
```

| Class | Fields |
| --- | --- |
| `IconStyleData` | `titleIconCollapsedColor`, `titleIconExpandedColor`, `selectedIconColor`, `unselectedIconColor`, `backgroundSelectedIconColor`, `trailingIcon`, `selectionCustomIcon`, `allowDefaultRotation` |
| `TextStyleData` | `titleStyle`, `itemTextStyle`, `selectedItemTextStyle` |
| `PaddingData` | `contentPadding`, `titlePadding`, `itemPadding`, `itemMargin` |

The title icon rotates when the list opens. To keep your own icon still, turn the
rotation off:

```dart
iconStyle: const IconStyleData(
  trailingIcon: Icon(Icons.more_horiz),
  allowDefaultRotation: false,
)
```

## Custom title and rows

`selectedTitleBuilder` returns the title text. It is also called when nothing is
selected, and then `hintText` is not used.

```dart
selectedTitleBuilder: (items) =>
    items.isEmpty ? 'Select options' : '${items.length} selected',
```

`itemBuilder` replaces the icon and the label of each row. The package still
handles taps, `itemPadding`, `itemMargin` and `hideLines`. The item icon and item
text styles no longer apply.

```dart
itemBuilder: (context, item, isSelected) => Row(
  children: [
    Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, size: 18),
    const SizedBox(width: 8),
    Expanded(child: Text(item.label)),
  ],
),
```

## Migrating to 1.2.0

Your code keeps working without changes. These names are deprecated and will be
removed in 2.0.0:

| Deprecated | Use instead |
| --- | --- |
| `ListSelectionWidget(...)` | `ListSelectionWidget.single(...)` or `ListSelectionWidget.multi(...)` |
| `IconStyleData.collapsedIconColor` | `IconStyleData.titleIconExpandedColor` |
| `IconStyleData.expandedIconColor` | `IconStyleData.titleIconCollapsedColor` |
| `IconStyleData.tailingIcon` | `IconStyleData.trailingIcon` |

The two old color names were swapped: `collapsedIconColor` colors the icon while
the list is open. Follow the table and your colors stay the same.

The re-export of `package:flutter/material.dart` and `dart:async` in
`list_selection_widget.dart` is deprecated too. If the editor says that "the
ability to import 'Widget' indirectly is deprecated", add the import to that file:

```dart
import 'package:flutter/material.dart';
```

## Full example

```dart
import 'package:flutter/material.dart';
import 'package:list_selection_widget/list_selection_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'List Selection Widget Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Demo(title: 'List Selection Widget Demo'),
    );
  }
}

class Demo extends StatefulWidget {
  const Demo({super.key, required this.title});

  final String title;

  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  final List<SelectionItem<String>> _listItems = [
    SelectionItem(value: 'flutter', label: 'Flutter'),
    SelectionItem(value: 'react_native', label: 'React Native'),
    SelectionItem(value: 'swift', label: 'Swift'),
    SelectionItem(value: 'kotlin', label: 'Kotlin'),
  ];

  SelectionItem<String>? _selectedItem;
  List<SelectionItem<String>> _multiSelectedItems = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListSelectionWidget<String>.single(
              hintText: 'Select an item',
              listItems: _listItems,
              selectedValue: _selectedItem,
              onSingleItemSelected: (item) {
                setState(() {
                  _selectedItem = item;
                });
              },
              hideLines: true,
            ),
            const SizedBox(height: 30),
            ListSelectionWidget<String>.multi(
              hintText: 'Select multiple items',
              listItems: _listItems,
              multiSelectValues: _multiSelectedItems,
              onMultiItemsSelected: (items) {
                setState(() {
                  _multiSelectedItems = items;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
```

The [example app](https://github.com/RichardM20/list_selection_widget_package/tree/main/example)
has a screen for each option.

## Contributing

Report problems and suggest changes in the
[issue tracker](https://github.com/RichardM20/list_selection_widget_package/issues).
