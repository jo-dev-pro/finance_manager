import 'package:flutter/material.dart';

import '../../utils/number_formatter.dart';
import '../jtext.dart';

class DesktopEvaluationMetric {
  final String label;
  final String value;

  const DesktopEvaluationMetric({required this.label, required this.value});
}

class DesktopMonthlyEvaluationSummaryCard extends StatelessWidget {
  final String title;
  final String? badgeText;
  final String totalBalanceText;
  final String principalText;

  final num? profitLoss;
  final num? profitRate;
  final num? diffFromLastMonth;
  final bool isForeign;

  final List<DesktopEvaluationMetric> detailMetrics;

  const DesktopMonthlyEvaluationSummaryCard({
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
    final String formattedProfitRate =
        profitRate == null ? '' : ' (${profitRate!.toSignedPercent()})';
    final String formattedDiff = diffFromLastMonth == null
        ? '-'
        : diffFromLastMonth!.toSignedCurrency(isForeign: isForeign);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
                  role: JTextRole.titleMedium,
                  color: Colors.white70,
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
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
          const SizedBox(height: 8),
          JText(
            totalBalanceText,
            role: JTextRole.titleLarge,
            color: Colors.white,
            maxLines: 1,
            softWrap: false,
            fitScaleDown: true,
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              JText(
                '총 투자 원금',
                role: JTextRole.body,
                color: Colors.white70,
                maxLines: 1,
                overflow: true,
              ),
              const SizedBox(width: 12),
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
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              JText(
                '평가손익',
                role: JTextRole.body,
                color: Colors.white70,
              ),
              const SizedBox(width: 12),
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
                      const SizedBox(width: 6),
                      JText(
                        formattedProfitRate,
                        role: JTextRole.body,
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
            const SizedBox(height: 14),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 14),
            for (int i = 0; i < detailMetrics.length; i++) ...[
              _DesktopMetricRow(
                label: detailMetrics[i].label,
                value: detailMetrics[i].value,
              ),
              if (i < detailMetrics.length - 1) const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 14),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              JText(
                '전월 대비: ',
                role: JTextRole.body,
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

class _DesktopMetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _DesktopMetricRow({required this.label, required this.value});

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