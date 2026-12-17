import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_selector_header.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/desktop/desktop_summary_card.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../widgets/pension_account_list.dart';
import '../widgets/pension_portion_section.dart';
import '../widgets/desktop_pension_return_rate_chart.dart';

class DesktopPensionScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String lastMonth;
  final double totalBalance;
  final double totalPrincipal;
  final double totalProfitOrLoss;
  final double totalReturnRate;
  final double diffFromLastMonth;
  final double totalAccountWithdrawalSum;
  final List<Color> chartColors;
  final VoidCallback onMonthlyPensionTap;
  final VoidCallback onSummaryTap;
  final ValueChanged<String> onAccountTap;

  const DesktopPensionScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.lastMonth,
    required this.totalBalance,
    required this.totalPrincipal,
    required this.totalProfitOrLoss,
    required this.totalReturnRate,
    required this.diffFromLastMonth,
    required this.totalAccountWithdrawalSum,
    required this.chartColors,
    required this.onMonthlyPensionTap,
    required this.onSummaryTap,
    required this.onAccountTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '연금 자산 현황',
        actions: [
          ElevatedButton.icon(
            onPressed: onMonthlyPensionTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade600,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              '월말연금',
              style: AppTextStyles.body(
                context,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.indigo.shade100),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DesktopMonthSelectorHeader(
                    months: months,
                    currentMonth: currentMonth,
                  ),
                  Text(
                    '전월 비교: $lastMonth',
                    style: AppTextStyles.caption(
                      context,
                      color: Colors.indigo.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: onSummaryTap,
                      borderRadius: BorderRadius.circular(12),
                      child: DesktopSummaryCard(
                        title: '연금 자산',
                        mainAmountText: totalBalance.toWon(),
                        principalText: totalPrincipal.toWon(),
                        profitLoss: totalProfitOrLoss,
                        profitRate: totalReturnRate,
                        diffFromLastMonth: diffFromLastMonth,
                        extraSubWidgets: [
                          if (totalAccountWithdrawalSum > 0)
                            JText(
                              '누적 인출: ${totalAccountWithdrawalSum.round().toWon()}',
                              role: JTextRole.caption,
                              style: AppTextStyles.caption(
                                context,
                                color: Colors.white70,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const DesktopSectionTitle('계좌 목록'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.indigo.shade100),
                      ),
                      child: PensionAccountList(
                        currentMonth: currentMonth,
                        lastMonth: lastMonth,
                        onAccountTap: onAccountTap,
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
                              const DesktopSectionTitle('계좌별 평가 비중'),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.indigo.shade100,
                                  ),
                                ),
                                child: PensionPortionSection(
                                  currentMonth: currentMonth,
                                  chartColors: chartColors,
                                ),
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
                              const DesktopSectionTitle('계좌별 월말 수익률 추이 (%)'),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.indigo.shade100,
                                  ),
                                ),
                                child: DesktopPensionReturnRateChart(
                                  currentMonth: currentMonth,
                                  months: months,
                                  chartColors: chartColors,
                                ),
                              ),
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
