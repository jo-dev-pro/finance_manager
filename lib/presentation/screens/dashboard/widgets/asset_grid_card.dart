import 'package:flutter/material.dart';

import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/jtext.dart';

class AssetGridCard extends StatelessWidget {
  const AssetGridCard({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.title,
    required this.amountWon,
    required this.diffAmount,
    this.diffStyle,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final String title;
  final String amountWon;
  final double diffAmount;
  final TextStyle? diffStyle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 1. 상단 헤더 (아이콘, 자산명, 메인 금액)
            // 1. 상단 헤더 (아이콘, 자산명, 메인 금액)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 왼쪽: 아이콘 + 자산명
                Flexible(
                  flex: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, color: iconColor, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: JText(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // 오른쪽: 메인 금액 (JText 내부의 FittedBox가 자동으로 글자 축소)
                Flexible(
                  flex: 6,
                  child: JText(
                    amountWon,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.primaryColor,
                    ),
                  ),
                ),
              ],
            ),

            // 2. 하단 부가 정보 (전월 대비)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '전월 대비: ',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: diffAmount.toSignedPriceText(
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
