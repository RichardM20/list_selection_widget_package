import 'package:flutter/widgets.dart';

import '../model/models.dart';
import 'list_selection_widget_base.dart';

/// A title that opens a list of items to select from.
///
/// Use [ListSelectionWidget.single] to select one item and
/// [ListSelectionWidget.multi] to select several.
class ListSelectionWidget<T> extends ListSelectionWidgetBase<T> {
  /// Creates a list where one item can be selected.
  factory ListSelectionWidget.single({
    Key? key,
    required String hintText,
    required List<SelectionItem<T>> listItems,
    required SelectionItem<T>? selectedValue,
    required Function(SelectionItem<T>) onSingleItemSelected,
    bool? hideLines,
    Decoration? decoration,
    IconStyleData? iconStyle,
    TextStyleData? textStyle,
    PaddingData? paddingData,
    double? maxHeight,
    bool autoCollapsed = false,
    Duration animationDuration = const Duration(milliseconds: 200),
    bool initiallyExpanded = false,
    ValueChanged<bool>? onExpansionChanged,
    SelectionTitleBuilder<T>? selectedTitleBuilder,
    SelectionItemBuilder<T>? itemBuilder,
    bool allowReselect = false,
  }) {
    return ListSelectionWidget<T>._(
      key: key,
      hintText: hintText,
      listItems: listItems,
      selectedValue: selectedValue,
      onSingleItemSelected: onSingleItemSelected,
      hideLines: hideLines,
      decoration: decoration,
      iconStyle: iconStyle,
      textStyle: textStyle,
      paddingData: paddingData,
      maxHeight: maxHeight,
      autoCollapsed: autoCollapsed,
      animationDuration: animationDuration,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      selectedTitleBuilder: selectedTitleBuilder,
      itemBuilder: itemBuilder,
      allowReselect: allowReselect,
      isMultiSelection: false,
    );
  }

  /// Creates a list where several items can be selected.
  factory ListSelectionWidget.multi({
    Key? key,
    required String hintText,
    required List<SelectionItem<T>> listItems,
    required List<SelectionItem<T>> multiSelectValues,
    required Function(List<SelectionItem<T>>) onMultiItemsSelected,
    bool? hideLines,
    Decoration? decoration,
    IconStyleData? iconStyle,
    TextStyleData? textStyle,
    PaddingData? paddingData,
    double? maxHeight,
    bool autoCollapsed = false,
    Duration animationDuration = const Duration(milliseconds: 200),
    bool initiallyExpanded = false,
    ValueChanged<bool>? onExpansionChanged,
    SelectionTitleBuilder<T>? selectedTitleBuilder,
    SelectionItemBuilder<T>? itemBuilder,
  }) {
    return ListSelectionWidget<T>._(
      key: key,
      hintText: hintText,
      listItems: listItems,
      multiSelectValues: multiSelectValues,
      onMultiItemsSelected: onMultiItemsSelected,
      hideLines: hideLines,
      decoration: decoration,
      iconStyle: iconStyle,
      textStyle: textStyle,
      paddingData: paddingData,
      maxHeight: maxHeight,
      autoCollapsed: autoCollapsed,
      animationDuration: animationDuration,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      selectedTitleBuilder: selectedTitleBuilder,
      itemBuilder: itemBuilder,
      isMultiSelection: true,
    );
  }

  /// Creates a list whose mode depends on [isMultiSelection].
  @Deprecated(
    'Use ListSelectionWidget.single or ListSelectionWidget.multi instead. '
    'The generic constructor allows invalid selection configurations and will '
    'be removed in 2.0.0.',
  )
  const ListSelectionWidget({
    super.key,
    required super.hintText,
    required super.listItems,
    required super.isMultiSelection,
    super.multiSelectValues,
    super.onMultiItemsSelected,
    super.selectedValue,
    super.onSingleItemSelected,
    super.hideLines,
    super.decoration,
    super.iconStyle,
    super.textStyle,
    super.paddingData,
    super.maxHeight,
    super.autoCollapsed,
    super.animationDuration,
    super.initiallyExpanded,
    super.onExpansionChanged,
    super.selectedTitleBuilder,
    super.itemBuilder,
  });

  const ListSelectionWidget._({
    super.key,
    required super.hintText,
    required super.listItems,
    required super.isMultiSelection,
    super.multiSelectValues,
    super.onMultiItemsSelected,
    super.selectedValue,
    super.onSingleItemSelected,
    super.hideLines,
    super.decoration,
    super.iconStyle,
    super.textStyle,
    super.paddingData,
    super.maxHeight,
    super.autoCollapsed,
    super.animationDuration,
    super.initiallyExpanded,
    super.onExpansionChanged,
    super.selectedTitleBuilder,
    super.itemBuilder,
    super.allowReselect,
  });
}
