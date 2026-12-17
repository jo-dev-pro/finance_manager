import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_selector_header.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../core/widgets/mobile/mobile_summary_card.dart';
import '../widgets/mobile_pension_return_rate_chart.dart';
import '../widgets/pension_account_list.dart';
import '../widgets/pension_portion_section.dart';

class MobilePensionScreen extends StatelessWidget {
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

  const MobilePensionScreen({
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
      appBar: MobileAppBar(
        titleText: '연금 자산 현황',
        actions: [
          IconButton(
            onPressed: onMonthlyPensionTap,
            icon: const Icon(Icons.calendar_month_outlined),
            color: Colors.indigo.shade600,
          ),
        ],
      ),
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
                    InkWell(
                      onTap: onSummaryTap,
                      child: MobileSummaryCard(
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
                    const SizedBox(height: 12),
                    const MobileSectionTitle('계좌 목록'),
                    PensionAccountList(
                      currentMonth: currentMonth,
                      lastMonth: lastMonth,
                      onAccountTap: onAccountTap,
                    ),
                    const SizedBox(height: 12),
                    const MobileSectionTitle('계좌별 평가 비중'),
                    PensionPortionSection(
                      currentMonth: currentMonth,
                      chartColors: chartColors,
                    ),
                    const SizedBox(height: 12),
                    const MobileSectionTitle('계좌별 월말 수익률 추이 (%)'),
                    MobilePensionReturnRateChart(
                      currentMonth: currentMonth,
                      months: months,
                      chartColors: chartColors,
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
