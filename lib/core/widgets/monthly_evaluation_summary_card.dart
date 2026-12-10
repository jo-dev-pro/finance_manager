import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';
import '../utils/number_formatter.dart';
import 'jtext.dart';

// 주식,연금 평가요약 카드
class EvaluationMetric {
  final String label;
  final String value;

  const EvaluationMetric({required this.label, required this.value});
}

class MonthlyEvaluationSummaryCard extends StatelessWidget {
  final String title;
  final String? badgeText;
  final String totalBalanceText;
  final String principalText;

  // 숫자 값 전달 (위젯 대신 값 기반으로 처리)
  final num? profitLoss;
  final num? profitRate;
  final num? diffFromLastMonth;
  final bool isForeign;

  final List<EvaluationMetric> detailMetrics;

  const MonthlyEvaluationSummaryCard({
    super.key,
    required this.title,
    this.badgeText,
    required this.totalBalanceText,
    required this.principalText,
    this.profitLoss,
    this.profitRate,
    this.diffFromLastMonth,
    this.isForeign = false,
    this.detailMetrics = const [],
  });

  @override
  Widget build(BuildContext context) {
    final String formattedProfitLoss = profitLoss == null
        ? '-'
        : profitLoss!.toSignedCurrency(isForeign: isForeign);
    final String formattedProfitRate = profitRate == null
        ? ''
        : ' (${profitRate!.toSignedPercent()})';
    final String formattedDiff = diffFromLastMonth == null
        ? '-'
        : diffFromLastMonth!.toSignedCurrency(isForeign: isForeign);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo.shade600,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: JText(
                  title,
                  role: JTextRole.body,
                  color: Colors.white70,
                ),
              ),

              // 환율 등 배지
              if (badgeText != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: JText(
                    badgeText!,
                    role: JTextRole.caption,
                    color: Colors.white,
                    maxLines: 1,
                    softWrap: false,
                    overflow: true,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),

          // 총 자산 금액
          JText(
            totalBalanceText,
            role: JTextRole.titleLarge,
            color: Colors.white,
            maxLines: 1,
            softWrap: false,
            fitScaleDown: true,
          ),

          const SizedBox(height: 12),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),

          // 총 투자 원금
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              JText(
                '총 투자 원금',
                role: JTextRole.caption,
                color: Colors.white70,
                maxLines: 1,
                overflow: true,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: JText(
                  principalText,
                  role: JTextRole.number,
                  color: Colors.white,
                  maxLines: 1,
                  overflow: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // 평가손익 및 수익률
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

          if (detailMetrics.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 12),
            for (int i = 0; i < detailMetrics.length; i++) ...[
              _MetricColumn(
                label: detailMetrics[i].label,
                value: detailMetrics[i].value,
              ),
              if (i < detailMetrics.length - 1) const SizedBox(height: 6),
            ],
          ],

          const SizedBox(height: 12),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),

          // 전월 대비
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
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;

  const _MetricColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        JText(
          '$label: ',
          role: JTextRole.caption,
          color: Colors.white70,
        ),
        Flexible(
          child: JText(
            value,
            role: JTextRole.caption,
            color: Colors.white70,
            maxLines: 1,
            overflow: true,
          ),
        ),
      ],
    );
  }
}