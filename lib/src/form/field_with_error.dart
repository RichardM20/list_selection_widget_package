import 'package:flutter/widgets.dart';

import '../list_selection_widget/default_style.dart';
import '../theme/list_selection_theme.dart';

/// Shows [errorText] below [child].
class FieldWithError extends StatelessWidget {
  final String? errorText;
  final TextStyle? errorStyle;
  final Widget child;

  const FieldWithError({
    super.key,
    required this.child,
    this.errorText,
    this.errorStyle,
  });

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText,
                style: errorStyle ??
                    ListSelectionTheme.of(context).textStyle?.errorStyle ??
                    const TextStyle(color: DefaultStyle.red, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}
