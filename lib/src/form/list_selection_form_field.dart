import 'package:flutter/widgets.dart';

import '../controller/list_selection_controller.dart';
import '../list_selection_widget/list_selection_widget.dart';
import '../model/models.dart';
import '../model/selection_search.dart';
import 'field_with_error.dart';

/// A [ListSelectionWidget.single] that works inside a [Form].
///
/// The form validates, saves and resets it with its other fields. The error is
/// shown below the list. The list closes after a selection, and it can be used
/// with the keyboard.
class ListSelectionFormField<T> extends FormField<SelectionItem<T>> {
  /// Creates a form field.
  ///
  /// The parameters that [FormField] does not have work as in
  /// [ListSelectionWidget.single].
  ListSelectionFormField({
    super.key,
    required String hintText,
    required List<SelectionItem<T>> listItems,
    super.initialValue,
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    super.enabled,
    ValueChanged<SelectionItem<T>?>? onChanged,
    SelectionHeaderBuilder<T>? headerBuilder,
    SelectionTitleBuilder<T>? selectedTitleBuilder,
    SelectionItemBuilder<T>? itemBuilder,
    SelectionItemStateBuilder<T>? itemStateBuilder,
    SelectionSearch<T>? search,
    ListSelectionController<T>? controller,
    ValueChanged<bool>? onExpansionChanged,
    Decoration? decoration,
    IconStyleData? iconStyle,
    TextStyleData? textStyle,
    PaddingData? paddingData,
    bool? hideLines,
    double? maxHeight,
    bool autoCollapsed = true,
    bool initiallyExpanded = false,
    Duration animationDuration = const Duration(milliseconds: 200),
    bool keyboardNavigation = true,
    bool lazyRows = false,
    ListOpenMode? openMode,
    Decoration? overlayDecoration,
  }) : super(
          builder: (field) {
            void change(SelectionItem<T>? value) {
              field.didChange(value);
              onChanged?.call(value);
            }

            return FieldWithError(
              errorText: field.errorText,
              errorStyle: textStyle?.errorStyle,
              child: ListSelectionWidget<T>.single(
                hintText: hintText,
                listItems: listItems,
                selectedValue: field.value,
                onSingleItemSelected: change,
                onCleared: () => change(null),
                enabled: enabled,
                headerBuilder: headerBuilder,
                selectedTitleBuilder: selectedTitleBuilder,
                itemBuilder: itemBuilder,
                itemStateBuilder: itemStateBuilder,
                search: search,
                controller: controller,
                onExpansionChanged: onExpansionChanged,
                decoration: decoration,
                iconStyle: iconStyle,
                textStyle: textStyle,
                paddingData: paddingData,
                hideLines: hideLines,
                maxHeight: maxHeight,
                autoCollapsed: autoCollapsed,
                initiallyExpanded: initiallyExpanded,
                animationDuration: animationDuration,
                keyboardNavigation: keyboardNavigation,
                lazyRows: lazyRows,
                openMode: openMode,
                overlayDecoration: overlayDecoration,
              ),
            );
          },
        );
}

/// A [ListSelectionWidget.multi] that works inside a [Form].
///
/// The form validates, saves and resets it with its other fields. The error is
/// shown below the list. It can be used with the keyboard.
class MultiListSelectionFormField<T> extends FormField<List<SelectionItem<T>>> {
  /// Creates a form field.
  ///
  /// The parameters that [FormField] does not have work as in
  /// [ListSelectionWidget.multi].
  MultiListSelectionFormField({
    super.key,
    required String hintText,
    required List<SelectionItem<T>> listItems,
    super.initialValue = const [],
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    super.enabled,
    ValueChanged<List<SelectionItem<T>>>? onChanged,
    SelectionHeaderBuilder<T>? headerBuilder,
    SelectionTitleBuilder<T>? selectedTitleBuilder,
    SelectionItemBuilder<T>? itemBuilder,
    SelectionItemStateBuilder<T>? itemStateBuilder,
    SelectionSearch<T>? search,
    ListSelectionController<T>? controller,
    ValueChanged<bool>? onExpansionChanged,
    Decoration? decoration,
    IconStyleData? iconStyle,
    TextStyleData? textStyle,
    PaddingData? paddingData,
    bool? hideLines,
    double? maxHeight,
    bool autoCollapsed = false,
    bool initiallyExpanded = false,
    Duration animationDuration = const Duration(milliseconds: 200),
    bool keyboardNavigation = true,
    bool lazyRows = false,
    ListOpenMode? openMode,
    Decoration? overlayDecoration,
    int? maxSelections,
    SelectAllOption? selectAll,
  }) : super(
          builder: (field) {
            void change(List<SelectionItem<T>> value) {
              field.didChange(value);
              onChanged?.call(value);
            }

            return FieldWithError(
              errorText: field.errorText,
              errorStyle: textStyle?.errorStyle,
              child: ListSelectionWidget<T>.multi(
                hintText: hintText,
                listItems: listItems,
                multiSelectValues: field.value ?? const [],
                onMultiItemsSelected: change,
                enabled: enabled,
                headerBuilder: headerBuilder,
                selectedTitleBuilder: selectedTitleBuilder,
                itemBuilder: itemBuilder,
                itemStateBuilder: itemStateBuilder,
                search: search,
                controller: controller,
                onExpansionChanged: onExpansionChanged,
                decoration: decoration,
                iconStyle: iconStyle,
                textStyle: textStyle,
                paddingData: paddingData,
                hideLines: hideLines,
                maxHeight: maxHeight,
                autoCollapsed: autoCollapsed,
                initiallyExpanded: initiallyExpanded,
                animationDuration: animationDuration,
                keyboardNavigation: keyboardNavigation,
                lazyRows: lazyRows,
                openMode: openMode,
                overlayDecoration: overlayDecoration,
                maxSelections: maxSelections,
                selectAll: selectAll,
              ),
            );
          },
        );
}
