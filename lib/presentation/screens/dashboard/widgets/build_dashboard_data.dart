import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../core/widgets/summary_card.dart';
import 'asset_grid_card.dart';

class BuildDashboardData extends StatelessWidget {
  final dynamic summary;

  const BuildDashboardData({super.key, required this.summary});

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

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SummaryCard(
            title: '총 자산 평가액',
            mainAmountText: totalValuation.toWon(),
            principalText: totalInvested.toWon(),
            profitLossWidget: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                profitOrLoss.toSignedPriceText(
                  isDarkCard: true,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                returnRate.toSignedPercentText(
                  isDarkCard: true,
                  withParentheses: true,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            diffFromLastMonthWidget: diffFromLastMonth.toSignedPriceText(
              isDarkCard: true,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '※ 주식 합계에서 지니 계좌는 제외되었습니다.',
              style: TextStyle(fontSize: 14, color: Colors.red.shade600),
            ),
          ),

          const SizedBox(height: 12),
          const SectionTitle('자산별 현황'),

          GridView.count(
            crossAxisCount: context.isMobile ? 1 : 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 4,
            mainAxisExtent: 124,
            children: [
              AssetGridCard(
                icon: Icons.account_balance,
                backgroundColor: Colors.blue.shade100,
                iconColor: Colors.blue.shade800,
                title: '은행 잔액',
                amountWon: bankBalance.toWon(),
                diffAmount: bankDiff,
              ),
              AssetGridCard(
                icon: Icons.show_chart,
                backgroundColor: Colors.orange.shade100,
                iconColor: Colors.orange.shade800,
                title: '주식 평가액',
                amountWon: stockBalance.toWon(),
                diffAmount: stockDiff,
              ),
              AssetGridCard(
                icon: Icons.savings,
                backgroundColor: Colors.green.shade100,
                iconColor: Colors.green.shade800,
                title: '연금 평가액',
                amountWon: pensionBalance.toWon(),
                diffAmount: pensionDiff,
              ),
            ],
          ),

          const SizedBox(height: 12),
          const SectionTitle('자산 비중'),
          _buildAssetRatioChartCard(summary),
        ],
      ),
    );
  }

  Widget _buildAssetRatioChartCard(dynamic summary) {
    final double bank = ((summary.bankBalance ?? 0) as num).toDouble();
    final double stock = ((summary.stockBalance ?? 0) as num).toDouble();
    final double pension = ((summary.pensionBalance ?? 0) as num).toDouble();
    final double total = bank + stock + pension;

    if (total <= 0) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(child: Text('자산 데이터가 존재하지 않습니다.')),
        ),
      );
    }

    final double bankRatio = (bank / total) * 100;
    final double stockRatio = (stock / total) * 100;
    final double pensionRatio = (pension / total) * 100;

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
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegendItem(
                  color: Colors.blue.shade600,
                  label: '은행',
                  percentageRatio: bankRatio,
                ),
                _buildLegendItem(
                  color: Colors.orange.shade600,
                  label: '증권',
                  percentageRatio: stockRatio,
                ),
                _buildLegendItem(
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

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required double percentageRatio,
  }) {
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
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        Text(
          percentageRatio.toPercent(fractionDigits: 1),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
