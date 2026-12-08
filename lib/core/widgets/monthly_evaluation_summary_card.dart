import 'package:flutter/material.dart';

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
  final Widget profitLossRowWidget;
  final List<EvaluationMetric> detailMetrics;
  final Widget diffFromLastMonthWidget;

  const MonthlyEvaluationSummaryCard({
    super.key,
    required this.title,
    this.badgeText,
    required this.totalBalanceText,
    required this.principalText,
    required this.profitLossRowWidget,
    required this.detailMetrics,
    required this.diffFromLastMonthWidget,
  });

  @override
  Widget build(BuildContext context) {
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
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ),

              // 환율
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
                  child: Text(
                    badgeText!,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          // 총 자산 금액 (별도 줄)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: JText(
              totalBalanceText,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),

          // 총 투자 원금 & 평가 손익(수익률)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '총 투자 원금',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Flexible(
                child: JText(
                  principalText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: true,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '평가손익',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),

              profitLossRowWidget,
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

          Row(
            children: [
              const Text(
                '전월 대비: ',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              diffFromLastMonthWidget,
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
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        JText(
          value,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
