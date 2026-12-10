import 'package:flutter/material.dart';

import '../utils/number_formatter.dart';
import '../utils/responsive_extension.dart';
import 'jtext.dart';

// 각 탭별 상단의 요약 카드 (모바일/태블릿/데스크톱 반응형 대응)
class SummaryCard extends StatelessWidget {
  final String title;
  final String mainAmountText;
  final String? principalText;

  // 숫자 값 전달 (위젯 대신 값 기반으로 처리)
  final num? profitLoss;
  final num? profitRate;
  final num? diffFromLastMonth;
  final bool isForeign;

  // 추후 필요할 때만 덧붙일 수 있는 선택적 추가 위젯 슬롯
  final List<Widget>? extraSubWidgets;
  final EdgeInsetsGeometry? margin;

  const SummaryCard({
    super.key,
    required this.title,
    required this.mainAmountText,
    this.principalText,
    this.profitLoss,
    this.profitRate,
    this.diffFromLastMonth,
    this.isForeign = false,
    this.extraSubWidgets,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasProfitSection = profitLoss != null || profitRate != null;
    final bool hasMiddleSection = principalText != null || hasProfitSection;

    final String formattedProfitLoss =
        profitLoss == null
            ? '-'
            : profitLoss!.toSignedCurrency(isForeign: isForeign);
    final String formattedProfitRate =
        profitRate == null ? '' : ' (${profitRate!.toSignedPercent()})';
    final String formattedDiff =
        diffFromLastMonth == null
            ? '-'
            : diffFromLastMonth!.toSignedCurrency(isForeign: isForeign);

    return Container(
      width: double.infinity,
      margin: margin,
      padding: EdgeInsets.all(context.isDesktop ? 20 : 16),
      decoration: BoxDecoration(
        color: Colors.indigo.shade600,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JText(
            title,
            role: JTextRole.body,
            color: Colors.white70,
          ),
          const SizedBox(height: 6),

          JText(
            mainAmountText,
            role: JTextRole.titleLarge,
            color: Colors.white,
            maxLines: 1,
            softWrap: false,
            fitScaleDown: true,
          ),

          if (hasMiddleSection) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 12),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (principalText != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      JText(
                        '총 투자 원금',
                        role: JTextRole.caption,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: JText(
                          principalText!,
                          role: JTextRole.number,
                          color: Colors.white,
                          maxLines: 1,
                          overflow: true,
                        ),
                      ),
                    ],
                  ),
                ],
                if (principalText != null && hasProfitSection)
                  const SizedBox(height: 6),

                if (hasProfitSection) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      JText(
                        '평가손익',
                        role: JTextRole.caption,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (profitLoss != null)
                              JText(
                                formattedProfitLoss,
                                role: JTextRole.number,
                                signedValue: profitLoss,
                                isDarkCard: true,
                                maxLines: 1,
                                fitScaleDown: true,
                              ),
                            if (formattedProfitRate.isNotEmpty) ...[
                              const SizedBox(width: 4),
                              JText(
                                formattedProfitRate,
                                role: JTextRole.caption,
                                signedValue: profitRate,
                                isDarkCard: true,
                                maxLines: 1,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  if (extraSubWidgets != null && extraSubWidgets!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: extraSubWidgets!,
                    ),
                  ],
                ],
              ],
            ),
          ],

          if (diffFromLastMonth != null) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                JText(
                  '전월 대비: ',
                  role: JTextRole.caption,
                  color: Colors.white70,
                ),
                Flexible(
                  child: JText(
                    formattedDiff,
                    role: JTextRole.number,
                    signedValue: diffFromLastMonth,
                    isDarkCard: true,
                    maxLines: 1,
                    fitScaleDown: true,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}