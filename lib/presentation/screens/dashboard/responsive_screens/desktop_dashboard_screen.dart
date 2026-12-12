import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_main_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_selector_header.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/jcomment.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/summary_card.dart';

class DesktopDashboardScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final dynamic summary;

  const DesktopDashboardScreen({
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
      appBar: const DesktopMainAppBar(titleText: '대시보드'),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: DesktopMonthSelectorHeader(
                    months: months,
                    currentMonth: currentMonth,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '기준월 $currentMonth 자산 요약',
                  style: AppTextStyles.caption(
                    context,
                    color: Colors.indigo.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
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
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const DesktopSectionTitle('자산별 현황'),
                              _DesktopAssetCard(
                                icon: Icons.account_balance,
                                backgroundColor: Colors.indigo.shade50,
                                iconColor: Colors.indigo.shade700,
                                title: '은행 잔액',
                                amountWon: bankBalance.toWon(),
                                diffAmount: bankDiff,
                              ),
                              const SizedBox(height: 10),
                              _DesktopAssetCard(
                                icon: Icons.show_chart,
                                backgroundColor: Colors.orange.shade50,
                                iconColor: Colors.orange.shade800,
                                title: '주식 평가액',
                                amountWon: stockBalance.toWon(),
                                diffAmount: stockDiff,
                              ),
                              const SizedBox(height: 10),
                              _DesktopAssetCard(
                                icon: Icons.savings,
                                backgroundColor: Colors.teal.shade50,
                                iconColor: Colors.teal.shade800,
                                title: '연금 평가액',
                                amountWon: pensionBalance.toWon(),
                                diffAmount: pensionDiff,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const DesktopSectionTitle('자산 비중'),
                              _DesktopAssetRatioChartCard(summary: summary),
                            ],
                          ),
                        ),
                      ],
                    ),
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

class _DesktopAssetCard extends StatelessWidget {
  const _DesktopAssetCard({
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: iconColor, size: 17),
                    ),
                    const SizedBox(width: 10),
                    JText(
                      title,
                      role: JTextRole.titleMedium,
                      style: AppTextStyles.titleMedium(
                        context,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo.shade900,
                      ),
                      maxLines: 1,
                      overflow: true,
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: JText(
                    amountWon,
                    role: JTextRole.number,
                    emphasized: true,
                    style: AppTextStyles.number(
                      context,
                      emphasized: true,
                      color: Colors.indigo.shade900,
                    ),
                    maxLines: 1,
                    fitScaleDown: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                JText(
                  '전월 대비: ',
                  role: JTextRole.caption,
                  style: AppTextStyles.caption(
                    context,
                    color: Colors.grey.shade600,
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

class _DesktopAssetRatioChartCard extends StatelessWidget {
  final dynamic summary;

  const _DesktopAssetRatioChartCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final double bank = ((summary.bankBalance ?? 0) as num).toDouble();
    final double stock = ((summary.stockBalance ?? 0) as num).toDouble();
    final double pension = ((summary.pensionBalance ?? 0) as num).toDouble();
    final double total = bank + stock + pension;

    if (total <= 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.indigo.shade100),
        ),
        child: Center(
          child: Text(
            '자산 데이터가 존재하지 않습니다.',
            style: AppTextStyles.body(context, color: Colors.grey.shade600),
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 230,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 52,
                sections: [
                  if (bank > 0)
                    PieChartSectionData(
                      color: Colors.indigo.shade600,
                      value: bank,
                      title:
                          bankRatio >= 4
                              ? bankRatio.toPercent(fractionDigits: 1)
                              : '',
                      radius: 44,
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
                      radius: 44,
                      titleStyle: pieTitleStyle,
                    ),
                  if (pension > 0)
                    PieChartSectionData(
                      color: Colors.teal.shade600,
                      value: pension,
                      title:
                          pensionRatio >= 4
                              ? pensionRatio.toPercent(fractionDigits: 1)
                              : '',
                      radius: 44,
                      titleStyle: pieTitleStyle,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _DesktopLegendItem(
                color: Colors.indigo.shade600,
                label: '은행',
                percentageRatio: bankRatio,
              ),
              _DesktopLegendItem(
                color: Colors.orange.shade600,
                label: '증권',
                percentageRatio: stockRatio,
              ),
              _DesktopLegendItem(
                color: Colors.teal.shade600,
                label: '연금',
                percentageRatio: pensionRatio,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DesktopLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double percentageRatio;

  const _DesktopLegendItem({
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
            color: Colors.indigo.shade900,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          percentageRatio.toPercent(fractionDigits: 1),
          style: AppTextStyles.number(
            context,
            color: Colors.indigo.shade900,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}