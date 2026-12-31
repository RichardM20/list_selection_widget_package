import 'package:flutter/widgets.dart';

import '../../model/selection_search.dart';
import '../default_style.dart';
import '../list_style.dart';
import 'tappable.dart';

const _rowPadding = EdgeInsets.symmetric(horizontal: 4, vertical: 8);

/// The row that selects or clears every item.
class SelectAllRow extends StatelessWidget {
  final String label;
  final ListStyle style;

  /// Null when the list is disabled.
  final VoidCallback? onTap;

  const SelectAllRow({
    super.key,
    required this.label,
    required this.style,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      hasKeyboard: style.hasKeyboard,
      focusColor: style.focusColor,
      builder: (_, __) => Container(
        width: double.infinity,
        padding: _rowPadding,
        child: Text(
          label,
          style: TextStyle(
            color: style.iconStyle?.selectedIconColor ?? DefaultStyle.blue,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// What is shown when the search matches nothing.
class NoResults extends StatelessWidget {
  final SelectionSearch<Object?> search;
  final ListStyle style;

  const NoResults({super.key, required this.search, required this.style});

  @override
  Widget build(BuildContext context) {
    return search.emptyBuilder?.call(context) ??
        Padding(
          padding: _rowPadding,
          child: Semantics(
            liveRegion: true,
            child: Text(
              search.emptyText,
              style: style.readable(
                context,
                style.textStyle?.descriptionStyle ??
                    const TextStyle(color: DefaultStyle.darkGrey),
              ),
            ),
          ),
        );
  }
}
