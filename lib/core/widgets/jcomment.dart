import 'package:flutter/material.dart';

class JComment extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final bool selectable;
  final bool softWrap;
  final int? maxLines;
  final bool overflow;
  final bool fitScaleDown;

  const JComment(
    this.text, {
    super.key,
    this.style,
    this.softWrap = true,
    this.selectable = false,
    this.maxLines,
    this.overflow = false,
    this.fitScaleDown = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextOverflow? textOverflow = overflow ? TextOverflow.ellipsis : null;
    final resolvedStyle = (style ?? const TextStyle()).copyWith(
      overflow: textOverflow,
    );

    final Widget content = selectable
        ? SelectableText(
            text,
            maxLines: maxLines,
            style: resolvedStyle,
          )
        : Text(
            text,
            maxLines: maxLines,
            softWrap: softWrap,
            overflow: textOverflow,
            style: resolvedStyle,
          );

    if (!fitScaleDown) {
      return content;
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: content,
    );
  }
}