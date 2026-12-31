import 'package:flutter/widgets.dart';

import '../default_style.dart';

class ListSelectionWidgetDecoration extends StatelessWidget {
  final Widget child;
  final EdgeInsets? paddingContent;
  final Decoration? decoration;

  const ListSelectionWidgetDecoration({
    super.key,
    required this.child,
    this.paddingContent,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    EdgeInsets defaultPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 8,
    );
    const Decoration defaultDecoration = BoxDecoration(
      color: DefaultStyle.white,
      boxShadow: [
        BoxShadow(
          blurRadius: 1,
          spreadRadius: 0,
          color: DefaultStyle.shadow,
        ),
      ],
      borderRadius: BorderRadius.all(Radius.circular(4)),
    );
    return Container(
      width: double.infinity,
      decoration: decoration ?? defaultDecoration,
      padding: paddingContent ?? defaultPadding,
      child: child,
    );
  }
}
