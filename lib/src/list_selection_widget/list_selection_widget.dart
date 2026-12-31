import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import '../controller/list_selection_controller.dart';
import '../model/models.dart';
import '../model/selection_search.dart';
import '../selection/selection.dart';
import '../theme/list_selection_theme.dart';
import 'list_style.dart';
import 'overlay/floating_panel.dart';
import 'overlay/overlay_decoration.dart';
import 'widgets/cross_animation_widget.dart';
import 'widgets/keyboard_scope.dart';
import 'widgets/list_selection_widget_decoration.dart';
import 'widgets/list_selection_widget_item_content.dart';
import 'widgets/list_selection_widget_options.dart';
import 'widgets/list_selection_widget_top_content.dart';
import 'widgets/panel_rows.dart';
import 'widgets/search_field.dart';
import 'widgets/short_space_scroll.dart';

/// A title that opens a list of items to select from.
///
/// Use [ListSelectionWidget.single] to select one item and
/// [ListSelectionWidget.multi] to select several.
class ListSelectionWidget<T> extends StatefulWidget {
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

  /// Whether the widget can be used.
  final bool enabled;

  /// Builds the content of the title row, for example with chips or a counter.
  ///
  /// It replaces the title text and its icon. The row still opens and closes
  /// the list.
  final SelectionHeaderBuilder<T>? headerBuilder;

  /// Builds the content of each row and knows whether it is disabled or
  /// focused. It is used instead of [itemBuilder].
  final SelectionItemStateBuilder<T>? itemStateBuilder;

  /// Adds a search field above the items.
  final SelectionSearch<T>? search;

  /// How many items can be selected. When the limit is reached, the other items
  /// are disabled. It only applies to multiple selection.
  final int? maxSelections;

  /// Adds a row that selects or clears every item. It only applies to multiple
  /// selection.
  final SelectAllOption? selectAll;

  /// Opens, closes and clears the list from code.
  final ListSelectionController<T>? controller;

  /// Called when [controller] clears a single selection.
  final VoidCallback? onCleared;

  /// Whether the widget can be used with the keyboard: Tab to reach it, Enter or
  /// Space to open it and select, the arrows to move and Escape to close.
  ///
  /// By default it takes the value of the theme, or false.
  final bool? keyboardNavigation;

  /// Whether to build only the visible rows, for lists with many items.
  ///
  /// The list is then at most 320 pixels high unless [maxHeight] is set. With
  /// [ListOpenMode.inline] it cannot be used inside a parent that asks for its intrinsic size, such as
  /// `AlertDialog`.
  final bool lazyRows;

  /// Whether the list opens inside the page or over it.
  ///
  /// By default it takes the value of the theme, or [ListOpenMode.inline].
  final ListOpenMode? openMode;

  /// The decoration of the list with [ListOpenMode.overlay].
  ///
  /// By default it is [decoration] with a solid color and a shadow.
  final Decoration? overlayDecoration;

  /// Creates a list where one item can be selected.
  const ListSelectionWidget.single({
    super.key,
    required this.hintText,
    required this.listItems,
    required this.selectedValue,
    required Function(SelectionItem<T>) this.onSingleItemSelected,
    this.hideLines,
    this.decoration,
    this.iconStyle,
    this.textStyle,
    this.paddingData,
    this.maxHeight,
    this.autoCollapsed = false,
    this.animationDuration = const Duration(milliseconds: 200),
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.selectedTitleBuilder,
    this.itemBuilder,
    this.allowReselect = false,
    this.enabled = true,
    this.headerBuilder,
    this.itemStateBuilder,
    this.search,
    this.controller,
    this.keyboardNavigation,
    this.lazyRows = false,
    this.openMode,
    this.overlayDecoration,
    this.onCleared,
  })  : isMultiSelection = false,
        multiSelectValues = const [],
        onMultiItemsSelected = null,
        maxSelections = null,
        selectAll = null;

  /// Creates a list where several items can be selected.
  const ListSelectionWidget.multi({
    super.key,
    required this.hintText,
    required this.listItems,
    required List<SelectionItem<T>> this.multiSelectValues,
    required Function(List<SelectionItem<T>>) this.onMultiItemsSelected,
    this.hideLines,
    this.decoration,
    this.iconStyle,
    this.textStyle,
    this.paddingData,
    this.maxHeight,
    this.autoCollapsed = false,
    this.animationDuration = const Duration(milliseconds: 200),
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.selectedTitleBuilder,
    this.itemBuilder,
    this.enabled = true,
    this.headerBuilder,
    this.itemStateBuilder,
    this.search,
    this.controller,
    this.keyboardNavigation,
    this.lazyRows = false,
    this.openMode,
    this.overlayDecoration,
    this.maxSelections,
    this.selectAll,
  })  : isMultiSelection = true,
        selectedValue = null,
        onSingleItemSelected = null,
        allowReselect = false,
        onCleared = null,
        assert(maxSelections == null || maxSelections > 0);

  @override
  State<ListSelectionWidget<T>> createState() => _ListSelectionWidgetState<T>();
}

class _ListSelectionWidgetState<T> extends State<ListSelectionWidget<T>>
    implements ListSelectionDelegate<T> {
  final _headerFocus = FocusNode(debugLabel: 'ListSelectionWidget header');
  final _groupFocus = FocusNode(debugLabel: 'ListSelectionWidget');
  final _query = TextEditingController();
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
    _query.addListener(_onQueryChanged);
    widget.controller?.attach(this);
  }

  @override
  void didUpdateWidget(covariant ListSelectionWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(this);
    }
    final requestedValues = _readRequestedValues();
    if (_shouldResetSelection(oldWidget, requestedValues)) {
      _selection = _createSelection();
    }
    _requestedValues = requestedValues;
    final selection = _selection;
    if (selection is MultiSelection<T>) {
      selection.maxSelections = widget.maxSelections;
    }
  }

  @override
  void dispose() {
    widget.controller?.detach(this);
    _query.dispose();
    _groupFocus.dispose();
    _headerFocus.dispose();
    super.dispose();
  }

  @override
  bool get isExpanded => _isExpanded;

  @override
  List<SelectionItem<T>> get selectedItems => _selection.items;

  bool _shouldResetSelection(
    ListSelectionWidget<T> oldWidget,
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
    final style = ListStyle.resolve(widget, ListSelectionTheme.of(context));
    final list = switch (style.openMode) {
      ListOpenMode.inline => _buildInline(style),
      ListOpenMode.overlay => _buildOverlay(style),
    };
    if (!style.hasKeyboard) return list;

    return KeyboardScope(
      isActive: _isExpanded,
      focusNode: _groupFocus,
      firstNode: _headerFocus,
      onEscape: () => setExpanded(false),
      child: list,
    );
  }

  Widget _buildInline(ListStyle style) {
    return ListSelectionWidgetDecoration(
      decoration: style.decoration,
      paddingContent: style.paddingData?.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(style),
          CrossAnimationWidget(
            isExpanded: _isExpanded,
            duration: widget.animationDuration,
            child: _buildPanel(style),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay(ListStyle style) {
    return FloatingPanel(
      isOpen: _isExpanded,
      duration: widget.animationDuration,
      // What was tapped outside may take the focus, so it is not moved here.
      onDismiss: () => _changeExpanded(false),
      panel: ListSelectionWidgetDecoration(
        decoration: overlayDecorationOf(context, style),
        paddingContent: style.paddingData?.contentPadding,
        child: _buildPanel(style),
      ),
      child: ListSelectionWidgetDecoration(
        decoration: style.decoration,
        paddingContent: style.paddingData?.contentPadding,
        child: _buildHeader(style),
      ),
    );
  }

  Widget _buildHeader(ListStyle style) {
    return ListSelectionWidgetTitleContent<T>(
      title: _title,
      selectedItems: _selection.items,
      style: style,
      isExpanded: _isExpanded,
      isEnabled: widget.enabled,
      animationDuration: widget.animationDuration,
      focusNode: _headerFocus,
      headerBuilder: widget.headerBuilder,
      onTap: () => setExpanded(!_isExpanded),
    );
  }

  Widget _buildPanel(ListStyle style) {
    final isFloating = style.openMode == ListOpenMode.overlay;
    final items = _visibleItems;
    final search = widget.search;
    final rows = items.isEmpty && search != null
        ? NoResults(search: search, style: style)
        : ListSelectionWidgetOptions(
            maxHeight: style.maxHeight,
            isLazy: widget.lazyRows,
            isFloating: isFloating,
            itemCount: items.length,
            itemBuilder: (_, index) => _buildRow(items[index], style),
          );
    final selectAll = widget.selectAll;
    final selection = _selection;
    final hasSelectAll =
        selectAll != null && selection is MultiSelection<T> && items.isNotEmpty;
    if (search == null && !hasSelectAll) return rows;

    final panel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (search != null)
          search.fieldBuilder?.call(context, _query) ??
              SearchField(
                controller: _query,
                hintText: search.hintText,
                style: style,
              ),
        if (hasSelectAll)
          SelectAllRow(
            label: selection.canSelectMore(items)
                ? selectAll.selectLabel
                : selectAll.clearLabel,
            style: style,
            onTap: widget.enabled ? () => _onSelectAllTap(selection) : null,
          ),
        // Only a floating list has a limited height to share.
        if (isFloating) Flexible(child: rows) else rows,
      ],
    );
    return isFloating ? ShortSpaceScroll(child: panel) : panel;
  }

  Widget _buildRow(SelectionItem<T> item, ListStyle style) {
    return ListSelectionWidgetItemContent<T>(
      item: item,
      style: style,
      isSelected: _selection.contains(item),
      isEnabled: widget.enabled && _selection.canToggle(item),
      itemBuilder: widget.itemBuilder,
      itemStateBuilder: widget.itemStateBuilder,
      onTap: () => _onItemTap(item),
    );
  }

  List<SelectionItem<T>> get _visibleItems =>
      widget.search?.apply(widget.listItems, _query.text) ?? widget.listItems;

  void _onQueryChanged() {
    if (widget.search != null) setState(() {});
  }

  Selection<T> _createSelection() {
    if (widget.isMultiSelection) {
      return MultiSelection<T>(
        options: widget.listItems,
        selected: widget.multiSelectValues ?? const [],
        maxSelections: widget.maxSelections,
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
    if (mounted && widget.autoCollapsed) setExpanded(false);
  }

  void _onSelectAllTap(MultiSelection<T> selection) {
    final items = _visibleItems;
    final countBefore = selection.items.length;
    setState(() {
      if (selection.canSelectMore(items)) {
        selection.selectAll(items);
      } else {
        selection.deselectAll(items);
      }
    });
    // Disabled items do not change, so there may be nothing to report.
    if (selection.items.length != countBefore) _notifySelection();
  }

  /// Reports the selection. In single selection, no [item] means that it was
  /// cleared.
  void _notifySelection([SelectionItem<T>? item]) {
    if (widget.isMultiSelection) {
      widget.onMultiItemsSelected?.call(_selection.items);
    } else if (item != null) {
      widget.onSingleItemSelected?.call(item);
    } else {
      widget.onCleared?.call();
    }
    if (mounted) widget.controller?.notify();
  }

  @override
  void clearSelection() {
    if (_selection.items.isEmpty) return;
    setState(_selection.clear);
    _notifySelection();
  }

  @override
  void setExpanded(bool isExpanded) {
    if (_isExpanded == isExpanded) return;
    // Rows cannot keep the focus while the list is closed.
    if (!isExpanded && _groupFocus.hasFocus) _headerFocus.requestFocus();
    _changeExpanded(isExpanded);
  }

  void _changeExpanded(bool isExpanded) {
    if (_isExpanded == isExpanded) return;
    if (isExpanded) _query.clear();
    setState(() => _isExpanded = isExpanded);
    widget.onExpansionChanged?.call(isExpanded);
    if (mounted) widget.controller?.notify();
  }
}
