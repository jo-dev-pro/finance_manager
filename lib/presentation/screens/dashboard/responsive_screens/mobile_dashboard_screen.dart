import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/jcomment.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_main_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_selector_header.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../core/widgets/summary_card.dart';

class MobileDashboardScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final dynamic summary;

  const MobileDashboardScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final double totalValuation = (summary.totalValuation as num).toDouble();
    final double totalInvested = (summary.totalInvested as num).toDouble();
    final double profitOrLoss = (summary.profitOrLoss as num).toDouble();
    final double returnRate = (summary.returnRate as num).toDouble();

    final double bankBalance = (summary.bankBalance as num).toDouble();
    final double stockBalance = (summary.stockBalance as num).toDouble();
    final double pensionBalance = (summary.pensionBalance as num).toDouble();
    final double diffFromLastMonth =
        (summary.diffFromLastMonth as num).toDouble();

    final double bankDiff =
        ((summary.bankDiffFromLastMonth ?? 0) as num).toDouble();
    final double stockDiff =
        ((summary.stockDiffFromLastMonth ?? 0) as num).toDouble();
    final double pensionDiff =
        ((summary.pensionDiffFromLastMonth ?? 0) as num).toDouble();

    return Scaffold(
      appBar: const MobileMainAppBar(titleText: '대시보드'),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MobileMonthSelectorHeader(
              months: months,
              currentMonth: currentMonth,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SummaryCard(
                      title: '총 자산 평가액',
                      mainAmountText: totalValuation.toWon(),
                      principalText: totalInvested.toWon(),
                      profitLoss: profitOrLoss,
                      profitRate: returnRate,
                      diffFromLastMonth: diffFromLastMonth,
                    ),
                    JComment(
                      '※ 주식 합계에서 지니 계좌는 제외',
                      style: AppTextStyles.caption(
                        context,
                        color: Colors.red.shade600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const MobileSectionTitle('자산별 현황'),
                    _MobileAssetCard(
                      icon: Icons.account_balance,
                      backgroundColor: Colors.blue.shade100,
                      iconColor: Colors.blue.shade800,
                      title: '은행 잔액',
                      amountWon: bankBalance.toWon(),
                      diffAmount: bankDiff,
                    ),
                    const SizedBox(height: 8),
                    _MobileAssetCard(
                      icon: Icons.show_chart,
                      backgroundColor: Colors.orange.shade100,
                      iconColor: Colors.orange.shade800,
                      title: '주식 평가액',
                      amountWon: stockBalance.toWon(),
                      diffAmount: stockDiff,
                    ),
                    const SizedBox(height: 8),
                    _MobileAssetCard(
                      icon: Icons.savings,
                      backgroundColor: Colors.green.shade100,
                      iconColor: Colors.green.shade800,
                      title: '연금 평가액',
                      amountWon: pensionBalance.toWon(),
                      diffAmount: pensionDiff,
                    ),
                    const SizedBox(height: 12),
                    const MobileSectionTitle('자산 비중'),
                    _MobileAssetRatioChartCard(summary: summary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileAssetCard extends StatelessWidget {
  const _MobileAssetCard({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.title,
    required this.amountWon,
    required this.diffAmount,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final String title;
  final String amountWon;
  final double diffAmount;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
                          role: JTextRole.titleMedium,
                          style: AppTextStyles.titleMedium(
                            context,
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
                Flexible(
                  flex: 6,
                  child: JText(
                    amountWon,
                    role: JTextRole.number,
                    emphasized: true,
                    style: AppTextStyles.number(
                      context,
                      emphasized: true,
                      color: context.primaryColor,
                    ),
                    maxLines: 1,
                    fitScaleDown: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                JText(
                  '전월 대비: ',
                  role: JTextRole.caption,
                  style: AppTextStyles.caption(
                    context,
                    color: Colors.grey,
                  ),
                ),
                Flexible(
                  child: JText(
                    diffAmount.toSignedWon(),
                    role: JTextRole.number,
                    signedValue: diffAmount,
                    style: AppTextStyles.number(
                      context,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    fitScaleDown: true,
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

class _MobileAssetRatioChartCard extends StatelessWidget {
  final dynamic summary;

  const _MobileAssetRatioChartCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final double bank = ((summary.bankBalance ?? 0) as num).toDouble();
    final double stock = ((summary.stockBalance ?? 0) as num).toDouble();
    final double pension = ((summary.pensionBalance ?? 0) as num).toDouble();
    final double total = bank + stock + pension;

    if (total <= 0) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Text(
              '자산 데이터가 존재하지 않습니다.',
              style: AppTextStyles.body(context, color: Colors.grey),
            ),
          ),
        ),
      );
    }

    final double bankRatio = (bank / total) * 100;
    final double stockRatio = (stock / total) * 100;
    final double pensionRatio = (pension / total) * 100;

    final pieTitleStyle = AppTextStyles.caption(
      context,
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ).copyWith(fontSize: 11);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            SizedBox(
              height: 210,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 48,
                  sections: [
                    if (bank > 0)
                      PieChartSectionData(
                        color: Colors.blue.shade600,
                        value: bank,
                        title:
                            bankRatio >= 4
                                ? bankRatio.toPercent(fractionDigits: 1)
                                : '',
                        radius: 40,
                        titleStyle: pieTitleStyle,
                      ),
                    if (stock > 0)
                      PieChartSectionData(
                        color: Colors.orange.shade600,
                        value: stock,
                        title:
                            stockRatio >= 4
                                ? stockRatio.toPercent(fractionDigits: 1)
                                : '',
                        radius: 40,
                        titleStyle: pieTitleStyle,
                      ),
                    if (pension > 0)
                      PieChartSectionData(
                        color: Colors.green.shade600,
                        value: pension,
                        title:
                            pensionRatio >= 4
                                ? pensionRatio.toPercent(fractionDigits: 1)
                                : '',
                        radius: 40,
                        titleStyle: pieTitleStyle,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _MobileLegendItem(
                  color: Colors.blue.shade600,
                  label: '은행',
                  percentageRatio: bankRatio,
                ),
                _MobileLegendItem(
                  color: Colors.orange.shade600,
                  label: '증권',
                  percentageRatio: stockRatio,
                ),
                _MobileLegendItem(
                  color: Colors.green.shade600,
                  label: '연금',
                  percentageRatio: pensionRatio,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double percentageRatio;

  const _MobileLegendItem({
    required this.color,
    required this.label,
    required this.percentageRatio,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ',
          style: AppTextStyles.body(
            context,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          percentageRatio.toPercent(fractionDigits: 1),
          style: AppTextStyles.number(
            context,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}