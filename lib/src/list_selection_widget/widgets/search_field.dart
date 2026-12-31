import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import '../default_style.dart';
import '../list_style.dart';

/// The built-in search field. It does not need a Material ancestor.
class SearchField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final ListStyle style;

  const SearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.style,
  });

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  final _focusNode = FocusNode();
  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style.readable(
      context,
      DefaultTextStyle.of(context).style.merge(
            widget.style.textStyle?.searchStyle ??
                const TextStyle(color: DefaultStyle.black),
          ),
    );
    final hintColor = textStyle.color?.withAlpha(0x99);
    final accent =
        widget.style.iconStyle?.selectedIconColor ?? DefaultStyle.blue;

    return Semantics(
      label: widget.hintText,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Icon(DefaultStyle.search, size: 20, color: hintColor),
            const SizedBox(width: 10),
            Expanded(
              child: _gestures.buildGestureDetector(
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  children: [
                    ExcludeSemantics(
                      child: ValueListenableBuilder(
                        valueListenable: widget.controller,
                        builder: (_, value, child) => Opacity(
                            opacity: value.text.isEmpty ? 1 : 0, child: child),
                        child: Text(
                          widget.hintText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(color: hintColor),
                        ),
                      ),
                    ),
                    EditableText(
                      key: editableTextKey,
                      controller: widget.controller,
                      focusNode: _focusNode,
                      style: textStyle,
                      cursorColor: accent,
                      backgroundCursorColor: DefaultStyle.grey,
                      selectionColor: accent.withAlpha(0x55),
                      rendererIgnoresPointer: true,
                      autocorrect: false,
                      textInputAction: TextInputAction.search,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
