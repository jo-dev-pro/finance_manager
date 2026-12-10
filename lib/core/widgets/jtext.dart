import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';
import '../utils/responsive_extension.dart';

enum JTextRole {
  titleLarge,
  titleMedium,
  body,
  caption,
  number,
}

class JText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final JTextRole role;
  final bool emphasized;
  final Color? color;

  /// `+`면 빨강, `-`면 파랑, `0`이면 회색 적용 (단, [color] 지정 시 [color] 우선)
  final num? signedValue;
  final bool isDarkCard;
  final bool treatWindowsAsDesktop;

  final bool selectable;
  final bool softWrap;
  final int? maxLines;
  final bool overflow;
  final bool fitScaleDown;
  final AlignmentGeometry fitAlignment;

  const JText(
    this.text, {
    super.key,
    this.style,
    this.role = JTextRole.body,
    this.emphasized = false,
    this.color,
    this.signedValue,
    this.isDarkCard = false,
    this.treatWindowsAsDesktop = false,
    this.softWrap = true,
    this.selectable = true,
    this.maxLines,
    this.overflow = false,
    this.fitScaleDown = false,
    this.fitAlignment = Alignment.centerLeft,
  });

  TextStyle _defaultStyleByRole(BuildContext context) {
    switch (role) {
      case JTextRole.titleLarge:
        return AppTextStyles.titleLarge(
          context,
          color: color,
          treatWindowsAsDesktop: treatWindowsAsDesktop,
        );
      case JTextRole.titleMedium:
        return AppTextStyles.titleMedium(
          context,
          color: color,
          treatWindowsAsDesktop: treatWindowsAsDesktop,
        );
      case JTextRole.body:
        return AppTextStyles.body(
          context,
          color: color,
          treatWindowsAsDesktop: treatWindowsAsDesktop,
        );
      case JTextRole.caption:
        return AppTextStyles.caption(
          context,
          color: color,
          treatWindowsAsDesktop: treatWindowsAsDesktop,
        );
      case JTextRole.number:
        return AppTextStyles.number(
          context,
          color: color,
          emphasized: emphasized,
          treatWindowsAsDesktop: treatWindowsAsDesktop,
        );
    }
  }

  Color? _resolveColor() {
    if (color != null) return color;
    if (signedValue == null) return null;

    final Color positiveColor =
        isDarkCard ? const Color(0xFFFF8A80) : Colors.red.shade700;
    final Color negativeColor =
        isDarkCard ? const Color(0xFF82B1FF) : Colors.blue.shade700;
    const Color zeroColor = Colors.grey;

    if (signedValue! > 0) return positiveColor;
    if (signedValue! < 0) return negativeColor;
    return zeroColor;
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? _defaultStyleByRole(context);
    final resolvedColor = _resolveColor() ?? baseStyle.color;
    final TextOverflow? textOverflow = overflow ? TextOverflow.ellipsis : null;

    final resolvedStyle = baseStyle.copyWith(
      color: resolvedColor,
      overflow: textOverflow,
    );

    final Widget textWidget = selectable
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
      return textWidget;
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: fitAlignment,
      child: textWidget,
    );
  }
}