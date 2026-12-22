import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jcomment.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_selector_header.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../core/widgets/mobile/mobile_summary_card.dart';
import '../widgets/mobile_stock_return_rate_chart.dart';
import '../widgets/stock_account_grid.dart';
import '../widgets/stock_portion_section.dart';

class MobileStockScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String lastMonth;
  final double totalBalance;
  final double totalPrincipal;
  final double totalProfitOrLoss;
  final double totalReturnRate;
  final double totalPayoutSum;
  final double totalAccountWithdrawalSum;
  final int diffFromLastMonth;
  final Set<String> genieAccountIds;
  final List<Color> chartColors;
  final VoidCallback onRealtimeTap;
  final VoidCallback onMonthlyStockTap;
  final VoidCallback onTerminationInquiryTap;
  final VoidCallback onSummaryTap;
  final ValueChanged<String> onAccountTap;

  const MobileStockScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.lastMonth,
    required this.totalBalance,
    required this.totalPrincipal,
    required this.totalProfitOrLoss,
    required this.totalReturnRate,
    required this.totalPayoutSum,
    required this.totalAccountWithdrawalSum,
    required this.diffFromLastMonth,
    required this.genieAccountIds,
    required this.chartColors,
    required this.onRealtimeTap,
    required this.onMonthlyStockTap,
    required this.onTerminationInquiryTap,
    required this.onSummaryTap,
    required this.onAccountTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(
        titleText: '주식 자산 현황',
        actions: [
          IconButton(
            onPressed: onRealtimeTap,
            icon: const Icon(Icons.candlestick_chart),
            color: Colors.red,
            tooltip: '실시간',
          ),
          IconButton(
            onPressed: onTerminationInquiryTap,
            icon: const Icon(Icons.history),
            color: Colors.indigo.shade900,
            tooltip: '해지조회',
          ),
          IconButton(
            onPressed: onMonthlyStockTap,
            icon: const Icon(Icons.calendar_month_outlined),
            color: Colors.indigo.shade600,
            tooltip: '월말주식',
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
                        title: '주식 자산',
                        mainAmountText: totalBalance.round().toWon(),
                        principalText: totalPrincipal.round().toWon(),
                        profitLoss: totalProfitOrLoss.round(),
                        profitRate: totalReturnRate,
                        extraSubWidgets: [
                          if (totalPayoutSum > 0)
                            JText(
                              '누적 배당: ${totalPayoutSum.round().toWon()}',
                              role: JTextRole.caption,
                              style: AppTextStyles.caption(
                                context,
                                color: Colors.white70,
                              ),
                            ),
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
                        diffFromLastMonth: diffFromLastMonth,
                      ),
                    ),
                    JComment(
                      '※ 지니 계좌는 제외',
                      style: AppTextStyles.caption(
                        context,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const MobileSectionTitle('계좌 목록'),
                    StockAccountGrid(
                      currentMonth: currentMonth,
                      lastMonth: lastMonth,
                      lastAccountIds: genieAccountIds,
                      onAccountTap: onAccountTap,
                    ),
                    const SizedBox(height: 12),
                    const MobileSectionTitle('계좌별 평가 비중'),
                    StockPortionSection(
                      currentMonth: currentMonth,
                      chartColors: chartColors,
                    ),
                    const SizedBox(height: 12),
                    const MobileSectionTitle('계좌별 월말 수익률 추이 (%)'),
                    MobileStockReturnRateChart(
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
