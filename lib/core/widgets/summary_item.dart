import 'package:flutter/material.dart';

import '../utils/responsive_extension.dart';
import 'jtext.dart';

// 연금평가, 주식평가 상단의 카드내 항목별 위젯
class SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final num? signedValue;
  final bool isDarkCard;

  const SummaryItem({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.signedValue,
    this.isDarkCard = true,
  });

  @override
  Widget build(BuildContext context) {
    final valueWidget = JText(
      value,
      role: JTextRole.number,
      color: color ?? (signedValue == null ? Colors.white : null),
      signedValue: signedValue,
      isDarkCard: isDarkCard,
      maxLines: 1,
    );

    return context.isMobile
        ? Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: JText(
                label,
                role: JTextRole.body,
                color: Colors.white70,
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [Flexible(child: valueWidget)],
              ),
            ),
          ],
        )
        : Column(
          children: [
            JText(
              label,
              role: JTextRole.body,
              color: Colors.white70,
            ),
            const SizedBox(height: 4),
            valueWidget,
          ],
        );
  }
}