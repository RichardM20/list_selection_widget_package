import 'package:flutter/foundation.dart';

import '../model/models.dart';

/// Opens, closes and clears a list from code.
///
/// It works while the widget that uses it is on screen. Dispose it like any
/// other [ChangeNotifier]. It notifies its listeners when the user or this
/// controller opens or closes the list, or changes the selection.
class ListSelectionController<T> extends ChangeNotifier {
  ListSelectionDelegate<T>? _delegate;

  /// Whether a widget is using this controller.
  bool get isAttached => _delegate != null;

  /// Whether the list is open.
  bool get isExpanded => _delegate?.isExpanded ?? false;

  /// The selected items.
  List<SelectionItem<T>> get selectedItems =>
      _delegate?.selectedItems ?? const [];

  /// Opens the list.
  void open() => _attachedDelegate?.setExpanded(true);

  /// Closes the list.
  void close() => _attachedDelegate?.setExpanded(false);

  /// Opens the list if it is closed, and closes it if it is open.
  void toggle() => isExpanded ? close() : open();

  /// Removes every selected item.
  ///
  /// It calls `onMultiItemsSelected` with an empty list, or `onCleared` in
  /// single selection.
  void clear() => _attachedDelegate?.clearSelection();

  ListSelectionDelegate<T>? get _attachedDelegate {
    assert(
      isAttached,
      'This ListSelectionController is not used by any widget on screen.',
    );
    return _delegate;
  }
}

/// What a [ListSelectionController] needs from the widget it controls.
abstract interface class ListSelectionDelegate<T> {
  bool get isExpanded;
  List<SelectionItem<T>> get selectedItems;
  void setExpanded(bool isExpanded);
  void clearSelection();
}

/// Connects controllers to widgets. It is not part of the public API.
extension ListSelectionControllerBinding<T> on ListSelectionController<T> {
  void attach(ListSelectionDelegate<T> delegate) => _delegate = delegate;

  /// Does nothing if another widget took the controller in the meantime.
  void detach(ListSelectionDelegate<T> delegate) {
    if (identical(_delegate, delegate)) _delegate = null;
  }

  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
  void notify() => notifyListeners();
}
