import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jcomment.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_monthly_account_seletor_header.dart';
import '../../../../core/widgets/mobile/mobile_monthly_evaluation_summary_card.dart';
import '../../../../core/widgets/mobile/mobile_monthly_return_rate_chart_dialog.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_stock_account_balance.dart';
import '../../../../models/monthly_data/monthly_stock_balance.dart';
import '../../../../models/stock/stock_item.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../widgets/monthly_stock_account_summary_list.dart';

class MobileMonthlyStockSummaryScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String? selectedAccountValue;
  final List<MobileMonthAccountSelectorItem> accountFilterItems;
  final String? exchangeBadgeText;
  final String totalBalanceDisplayText;
  final double totalPrincipal;
  final double totalProfit;
  final double totalReturnRate;
  final double totalCashBalance;
  final double totalPayout;
  final double totalCumulativeWithdrawal;
  final double summaryDiffFromLastMonth;
  final List<Account> stockAccounts;
  final Map<String?, AccountName> accountNameMap;
  final Map<String, MonthlyStockAccountBalance> accountBalanceMap;
  final Map<String, Account> accountMap;
  final Map<String, StockItem> stockItemMap;
  final List<MonthlyStockBalance> filteredStockItems;
  final List<MonthlyStockBalance> lastItems;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<String?> onAccountChanged;

  const MobileMonthlyStockSummaryScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.selectedAccountValue,
    required this.accountFilterItems,
    required this.exchangeBadgeText,
    required this.totalBalanceDisplayText,
    required this.totalPrincipal,
    required this.totalProfit,
    required this.totalReturnRate,
    required this.totalCashBalance,
    required this.totalPayout,
    required this.totalCumulativeWithdrawal,
    required this.summaryDiffFromLastMonth,
    required this.stockAccounts,
    required this.accountNameMap,
    required this.accountBalanceMap,
    required this.accountMap,
    required this.stockItemMap,
    required this.filteredStockItems,
    required this.lastItems,
    required this.onMonthChanged,
    required this.onAccountChanged,
  });

  Widget _buildAccountLogoAndName({
    required BuildContext context,
    required String? logoUrl,
    required String accountName,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (logoUrl != null && logoUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              logoUrl,
              width: 18,
              height: 18,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Icon(
                    Icons.account_balance,
                    size: 15,
                    color: Colors.grey.shade600,
                  ),
            ),
          )
        else
          Icon(Icons.account_balance, size: 15, color: Colors.grey.shade600),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            accountName,
            style: AppTextStyles.caption(
              context,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(titleText: '주식 월말평가'),
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MobileMonthAccountSelectorHeader(
                months: months,
                currentMonth: currentMonth,
                onMonthChanged: onMonthChanged,
                selectedAccountValue: selectedAccountValue,
                accountItems: accountFilterItems,
                onAccountChanged: onAccountChanged,
              ),
              const SizedBox(height: 16),
              MobileMonthlyEvaluationSummaryCard(
                title: '평가액(현금포함)',
                badgeText: exchangeBadgeText,
                totalBalanceText: totalBalanceDisplayText,
                principalText: totalPrincipal.toCurrency(isForeign: false),
                profitLoss: totalProfit,
                profitRate: totalReturnRate,
                detailMetrics: [
                  MobileEvaluationMetric(
                    label: '현금잔액',
                    value: totalCashBalance.toCurrency(isForeign: false),
                  ),
                  MobileEvaluationMetric(
                    label: '누적 배당',
                    value: totalPayout.toCurrency(isForeign: false),
                  ),
                  MobileEvaluationMetric(
                    label: '누적 인출',
                    value: totalCumulativeWithdrawal.toCurrency(
                      isForeign: false,
                    ),
                  ),
                ],
                diffFromLastMonth: summaryDiffFromLastMonth,
              ),
              JComment(
                '※ 지니 계좌는 제외',
                style: AppTextStyles.caption(
                  context,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('계좌별 현금 및 자금 요약'),
              MonthlyStockAccountSummaryList(
                stockAccounts: stockAccounts,
                accountNameMap: accountNameMap,
                accountBalanceMap: accountBalanceMap,
                selectedAccountId: selectedAccountValue,
                targetMonth: currentMonth,
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('보유 종목별 월말 내역'),
              if (filteredStockItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      '$currentMonth에 등록된 주식 월말 데이터가 없습니다.',
                      style: AppTextStyles.body(context, color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredStockItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredStockItems[index];
                    final matchedAcc = accountMap[item.accountId];
                    final nameObj =
                        matchedAcc != null
                            ? accountNameMap[matchedAcc.accountNameId]
                            : null;
                    final accountName = nameObj?.accountName ?? '주식계좌';
                    final isForeign = matchedAcc?.isForeignCurrency ?? false;

                    final stock = stockItemMap[item.stockItemId];
                    final stockNameOnly = stock?.itemName ?? '알 수 없는 종목';
                    final stockCode = stock?.stockCode ?? '';
                    final displayName =
                        stockCode.isNotEmpty
                            ? '$stockNameOnly ($stockCode)'
                            : stockNameOnly;

                    final itemBalance = item.quantity * item.currentPrice;

                    final lastItem = lastItems.firstWhereOrNull(
                      (prev) =>
                          prev.accountId == item.accountId &&
                          prev.stockItemId == item.stockItemId,
                    );
                    final lastBalance =
                        lastItem != null
                            ? lastItem.quantity * lastItem.currentPrice
                            : 0.0;
                    final diffFromLastMonth = itemBalance - lastBalance;
                    final itemProfit =
                        (itemBalance +
                            item.totalPayout +
                            item.totalWithdrawal) -
                        item.principal;
                    final itemReturnRate =
                        item.principal > 0
                            ? (itemProfit / item.principal) * 100
                            : 0.0;

                    return Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap:
                            () => MobileMonthlyReturnRateChartDialog.show(
                              context,
                              titleText: '$displayName 월별 수익률 (%)',
                              accountName: accountName,
                              logoUrl: matchedAcc?.logoUrl,
                              rateCalculator: (dialogRef, ym) {
                                final monthItems =
                                    dialogRef
                                        .watch(monthlyStockBalanceProvider(ym))
                                        .value ??
                                    [];
                                final matchedItems = monthItems.where(
                                  (prev) =>
                                      prev.accountId == item.accountId &&
                                      prev.stockItemId == item.stockItemId,
                                );
                                final totalBal = matchedItems.fold<double>(
                                  0.0,
                                  (sum, prev) =>
                                      sum + (prev.quantity * prev.currentPrice),
                                );
                                final totalPayout = matchedItems.fold<double>(
                                  0.0,
                                  (sum, prev) => sum + prev.totalPayout,
                                );
                                final totalWithdrawal = matchedItems
                                    .fold<double>(
                                      0.0,
                                      (sum, prev) => sum + prev.totalWithdrawal,
                                    );
                                final totalPrin = matchedItems.fold<double>(
                                  0.0,
                                  (sum, prev) => sum + prev.principal,
                                );
                                if (totalPrin <= 0) return 0.0;
                                final profit =
                                    (totalBal + totalPayout + totalWithdrawal) -
                                    totalPrin;
                                return (profit / totalPrin) * 100;
                              },
                            ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: AppTextStyles.titleMedium(
                                  context,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: _buildAccountLogoAndName(
                                      context: context,
                                      logoUrl: matchedAcc?.logoUrl,
                                      accountName: accountName,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  JText(
                                    '수량: ${item.quantity.toCommaString()} · 현재가: ${item.currentPrice.toCurrency(isForeign: isForeign)}',
                                    role: JTextRole.caption,
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '평가액',
                                    style: AppTextStyles.body(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  JText(
                                    itemBalance.toCurrency(
                                      isForeign: isForeign,
                                    ),
                                    role: JTextRole.number,
                                    style: AppTextStyles.number(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '원금',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  JText(
                                    item.principal.toCurrency(
                                      isForeign: isForeign,
                                    ),
                                    role: JTextRole.number,
                                    style: AppTextStyles.number(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '손익',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      JText(
                                        itemProfit.toSignedCurrency(
                                          isForeign: isForeign,
                                        ),
                                        role: JTextRole.number,
                                        signedValue: itemProfit,
                                        style: AppTextStyles.number(
                                          context,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      JText(
                                        ' (${itemReturnRate.toSignedPercent()})',
                                        role: JTextRole.caption,
                                        signedValue: itemReturnRate,
                                        style: AppTextStyles.caption(
                                          context,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              JText(
                                '당월 인출: ${item.monthlyWithdrawal.toCurrency(isForeign: isForeign)}',
                                role: JTextRole.caption,
                                style: AppTextStyles.caption(
                                  context,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              JText(
                                '누적 인출: ${item.totalWithdrawal.toCurrency(isForeign: isForeign)}',
                                role: JTextRole.caption,
                                style: AppTextStyles.caption(
                                  context,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    JText(
                                      '당월 배당: ${item.monthlyPayout.toCurrency(isForeign: isForeign)}',
                                      role: JTextRole.caption,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.teal.shade700,
                                      ),
                                    ),
                                    JText(
                                      '누적 배당: ${item.totalPayout.toCurrency(isForeign: isForeign)}',
                                      role: JTextRole.caption,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.teal.shade900,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 16, color: Colors.black12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '전월 대비: ',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  JText(
                                    diffFromLastMonth.toSignedCurrency(
                                      isForeign: isForeign,
                                    ),
                                    role: JTextRole.number,
                                    signedValue: diffFromLastMonth,
                                    style: AppTextStyles.number(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
