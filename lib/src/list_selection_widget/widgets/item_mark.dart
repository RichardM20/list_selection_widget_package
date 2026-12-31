import 'package:flutter/widgets.dart';

import '../../model/models.dart';
import '../default_style.dart';
import 'icon.dart';

/// The icon at the start of a row that shows whether the item is selected.
class ItemMark extends StatelessWidget {
  final bool isSelected;
  final IconStyleData? style;

  const ItemMark({super.key, required this.isSelected, this.style});

  @override
  Widget build(BuildContext context) {
    final icon = isSelected ? style?.selectedIcon : style?.unselectedIcon;
    if (icon != null) return _spaced(icon);

    final mark = style?.mark ?? SelectionMark.arrow;
    if (style?.selectionCustomIcon != null || mark == SelectionMark.arrow) {
      return _spaced(_buildCircledIcon());
    }
    if (mark == SelectionMark.none) return const SizedBox.shrink();
    return _spaced(
      SizedBox.square(dimension: 20, child: _buildMark(mark)),
    );
  }

  Widget _spaced(Widget icon) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 10),
        child: icon,
      );

  Color get _color => isSelected
      ? style?.selectedIconColor ?? DefaultStyle.blue
      : style?.unselectedIconColor ?? DefaultStyle.grey;

  Widget? _buildMark(SelectionMark mark) {
    final (on, off) = switch (mark) {
      SelectionMark.radio => (DefaultStyle.radioOn, DefaultStyle.radioOff),
      SelectionMark.checkbox => (
          DefaultStyle.checkboxOn,
          DefaultStyle.checkboxOff
        ),
      _ => (DefaultStyle.check, null),
    };
    final icon = isSelected ? on : off;
    return icon == null ? null : Icon(icon, size: 20, color: _color);
  }

  Widget _buildCircledIcon() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected
            ? style?.backgroundSelectedIconColor ?? DefaultStyle.white
            : DefaultStyle.grey100,
        shape: BoxShape.circle,
      ),
      child: IconContent(icon: style?.selectionCustomIcon, color: _color),
    );
  }
}
