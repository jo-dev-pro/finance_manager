import 'package:flutter/material.dart';

import '../../utils/app_text_styles.dart';

class DesktopSectionTitle extends StatelessWidget {
  final String title;
  final double topSpacing;
  final double bottomSpacing;
  final Color? color;

  const DesktopSectionTitle(
    this.title, {
    super.key,
    this.topSpacing = 14.0,
    this.bottomSpacing = 12.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: topSpacing,
        bottom: bottomSpacing,
        left: 4.0,
      ),
      child: Text(
        title,
        style: AppTextStyles.titleMedium(
          context,
          color: color ?? Colors.indigo.shade900,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}