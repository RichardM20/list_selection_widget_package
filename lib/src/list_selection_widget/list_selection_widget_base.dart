import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import '../model/models.dart';
import '../selection/selection.dart';
import 'widgets/cross_animation_widget.dart';
import 'widgets/list_selection_widget_decoration.dart';
import 'widgets/list_selection_widget_item_content.dart';
import 'widgets/list_selection_widget_options.dart';
import 'widgets/list_selection_widget_top_content.dart';

/// The base of [ListSelectionWidget]. Use that class instead of this one.
class ListSelectionWidgetBase<T> extends StatefulWidget {
  /// The title shown while nothing is selected.
  final String hintText;

  /// The items to choose from.
  final List<SelectionItem<T>> listItems;

  /// Whether several items can be selected at once.
  final bool isMultiSelection;

  /// The selected items when [isMultiSelection] is true, matched by value.
  final List<SelectionItem<T>>? multiSelectValues;

  /// Called with all the selected items when the selection changes.
  final Function(List<SelectionItem<T>>)? onMultiItemsSelected;

  /// The selected item in single selection, matched by value.
  final SelectionItem<T>? selectedValue;

  /// Called with the item that was selected.
  final Function(SelectionItem<T>)? onSingleItemSelected;

  /// Whether to hide the separator lines between items.
  final bool? hideLines;

  /// The decoration of the whole widget.
  final Decoration? decoration;

  /// The style of the title and item icons.
  final IconStyleData? iconStyle;

  /// The text styles of the title and the items.
  final TextStyleData? textStyle;

  /// The padding of each part of the widget.
  final PaddingData? paddingData;

  /// The maximum height of the open list. It scrolls when it does not fit.
  final double? maxHeight;

  /// Whether the list closes after an item is tapped.
  final bool autoCollapsed;

  /// How long the list takes to open or close.
  final Duration animationDuration;

  /// Whether the list starts open.
  final bool initiallyExpanded;

  /// Called with true when the list opens and false when it closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Builds the title text from the selected items.
  final SelectionTitleBuilder<T>? selectedTitleBuilder;

  /// Builds the content of each item row.
  final SelectionItemBuilder<T>? itemBuilder;

  /// Whether tapping the item that is already selected counts as a selection.
  ///
  /// When true, that tap calls [onSingleItemSelected] again and collapses the
  /// list if [autoCollapsed] is true. When false, which is the default, the tap
  /// is ignored. It only applies to single selection.
  final bool allowReselect;

  const ListSelectionWidgetBase({
    super.key,
    required this.listItems,
    required this.hintText,
    required this.isMultiSelection,
    this.multiSelectValues = const [],
    this.onMultiItemsSelected,
    this.hideLines,
    this.decoration,
    this.iconStyle,
    this.textStyle,
    this.paddingData,
    this.maxHeight,
    this.selectedValue,
    this.onSingleItemSelected,
    this.autoCollapsed = false,
    this.animationDuration = const Duration(milliseconds: 200),
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.selectedTitleBuilder,
    this.itemBuilder,
    this.allowReselect = false,
  });

  @override
  State<ListSelectionWidgetBase<T>> createState() =>
      _ListSelectionWidgetBaseState<T>();
}

class _ListSelectionWidgetBaseState<T>
    extends State<ListSelectionWidgetBase<T>> {
  late Selection<T> _selection;
  late bool _isExpanded;

  /// The values that the parent last asked to select. It is a copy, so a list
  /// that the parent changes in place is noticed too.
  late List<T> _requestedValues;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
    _requestedValues = _readRequestedValues();
    _selection = _createSelection();
  }

  @override
  void didUpdateWidget(covariant ListSelectionWidgetBase<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final requestedValues = _readRequestedValues();
    if (_shouldResetSelection(oldWidget, requestedValues)) {
      _selection = _createSelection();
    }
    _requestedValues = requestedValues;
  }

  bool _shouldResetSelection(
    ListSelectionWidgetBase<T> oldWidget,
    List<T> requestedValues,
  ) {
    if (oldWidget.isMultiSelection != widget.isMultiSelection ||
        !listEquals(_requestedValues, requestedValues)) {
      return true;
    }
    // When the parent never passes a selection, the widget keeps its own. A
    // rebuild with equal options in a new list must not clear it.
    if (requestedValues.isEmpty &&
        _hasSameOptions(oldWidget.listItems, widget.listItems)) {
      return false;
    }
    return oldWidget.listItems != widget.listItems ||
        oldWidget.selectedValue != widget.selectedValue ||
        oldWidget.multiSelectValues != widget.multiSelectValues;
  }

  bool _hasSameOptions(List<SelectionItem<T>> a, List<SelectionItem<T>> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].value != b[i].value || a[i].label != b[i].label) return false;
    }
    return true;
  }

  List<T> _readRequestedValues() {
    final selected = widget.selectedValue;
    return [
      if (widget.isMultiSelection)
        for (final item in widget.multiSelectValues ?? <SelectionItem<T>>[])
          item.value
      else if (selected != null)
        selected.value,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListSelectionWidgetDecoration(
      decoration: widget.decoration,
      paddingContent: widget.paddingData?.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListSelectionWidgetTitleContent(
            title: _title,
            hasDefaultDecoration: widget.decoration == null,
            padding: widget.paddingData?.titlePadding,
            titleStyle: widget.textStyle?.titleStyle,
            iconStyle: widget.iconStyle,
            isExpanded: _isExpanded,
            animationDuration: widget.animationDuration,
            onTap: () => _setExpanded(!_isExpanded),
          ),
          CrossAnimationWidget(
            isExpanded: _isExpanded,
            duration: widget.animationDuration,
            child: ListSelectionWidgetOptions(
              maxHeight: widget.maxHeight,
              children: [
                for (final item in widget.listItems)
                  ListSelectionWidgetItemContent<T>(
                    item: item,
                    hasDefaultDecoration: widget.decoration == null,
                    isSelected: _selection.contains(item),
                    hideLines: widget.hideLines,
                    iconStyle: widget.iconStyle,
                    textStyle: widget.textStyle,
                    paddingData: widget.paddingData,
                    itemBuilder: widget.itemBuilder,
                    onTap: () => _onItemTap(item),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Selection<T> _createSelection() {
    if (widget.isMultiSelection) {
      return MultiSelection<T>(
        options: widget.listItems,
        selected: widget.multiSelectValues ?? const [],
      );
    }
    return SingleSelection<T>(
      options: widget.listItems,
      selected: widget.selectedValue,
    );
  }

  String get _title {
    final items = _selection.items;
    final titleBuilder = widget.selectedTitleBuilder;
    if (titleBuilder != null) return titleBuilder(items);
    if (items.isEmpty) return widget.hintText;
    return items.map((item) => item.label).join(', ');
  }

  void _onItemTap(SelectionItem<T> item) {
    final hasChanged = _selection.toggle(item);
    if (!hasChanged && !widget.allowReselect) return;

    setState(() {});
    _notifySelection(item);
    if (mounted && widget.autoCollapsed && _isExpanded) _setExpanded(false);
  }

  void _notifySelection(SelectionItem<T> item) {
    if (widget.isMultiSelection) {
      widget.onMultiItemsSelected?.call(_selection.items);
    } else {
      widget.onSingleItemSelected?.call(item);
    }
  }

  void _setExpanded(bool isExpanded) {
    setState(() => _isExpanded = isExpanded);
    widget.onExpansionChanged?.call(isExpanded);
  }
}
