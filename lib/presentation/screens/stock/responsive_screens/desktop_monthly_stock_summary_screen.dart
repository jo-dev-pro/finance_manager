import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_monthly_account_seletor_header.dart';
import '../../../../core/widgets/desktop/desktop_monthly_evaluation_summary_card.dart';
import '../../../../core/widgets/desktop/desktop_monthly_return_rate_chart_dialog.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/jcomment.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/stock/monthly_stock_account_balance.dart';
import '../../../../models/stock/monthly_stock_balance.dart';
import '../../../../models/stock/stock_item.dart';
import '../../../../providers/stock/monthly_stock_balance_provider.dart';
import '../widgets/monthly_stock_account_summary_list.dart';

class DesktopMonthlyStockSummaryScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String? selectedAccountValue;
  final List<DesktopMonthAccountSelectorItem> accountFilterItems;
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

  const DesktopMonthlyStockSummaryScreen({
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
                    color: Colors.indigo.shade600,
                  ),
            ),
          )
        else
          Icon(Icons.account_balance, size: 15, color: Colors.indigo.shade600),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            accountName,
            style: AppTextStyles.caption(
              context,
              color: Colors.indigo.shade800,
              fontWeight: FontWeight.w600,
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
      appBar: const DesktopAppBar(titleText: '주식 월말평가'),
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: DesktopMonthAccountSelectorHeader(
                        months: months,
                        currentMonth: currentMonth,
                        onMonthChanged: onMonthChanged,
                        selectedAccountValue: selectedAccountValue,
                        accountItems: accountFilterItems,
                        onAccountChanged: onAccountChanged,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '종목 ${filteredStockItems.length}건',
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
              DesktopMonthlyEvaluationSummaryCard(
                title: '평가액(현금포함)',
                badgeText: exchangeBadgeText,
                totalBalanceText: totalBalanceDisplayText,
                principalText: totalPrincipal.toCurrency(isForeign: false),
                profitLoss: totalProfit,
                profitRate: totalReturnRate,
                detailMetrics: [
                  DesktopEvaluationMetric(
                    label: '현금잔액',
                    value: totalCashBalance.toCurrency(isForeign: false),
                  ),
                  DesktopEvaluationMetric(
                    label: '누적 배당',
                    value: totalPayout.toCurrency(isForeign: false),
                  ),
                  DesktopEvaluationMetric(
                    label: '누적 인출',
                    value: totalCumulativeWithdrawal.toCurrency(
                      isForeign: false,
                    ),
                  ),
                ],
                diffFromLastMonth: summaryDiffFromLastMonth,
              ),
              const SizedBox(height: 4),
              JComment(
                '※ 지니 계좌는 제외',
                style: AppTextStyles.caption(
                  context,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const DesktopSectionTitle('계좌별 현금 및 자금 요약'),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: MonthlyStockAccountSummaryList(
                            stockAccounts: stockAccounts,
                            accountNameMap: accountNameMap,
                            accountBalanceMap: accountBalanceMap,
                            selectedAccountId: selectedAccountValue,
                            targetMonth: currentMonth,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const DesktopSectionTitle('보유 종목별 월말 내역'),
                        if (filteredStockItems.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.indigo.shade100),
                            ),
                            child: Center(
                              child: Text(
                                '$currentMonth에 등록된 주식 월말 데이터가 없습니다.',
                                style: AppTextStyles.body(
                                  context,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredStockItems.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = filteredStockItems[index];
                              final matchedAcc = accountMap[item.accountId];
                              final nameObj =
                                  matchedAcc != null
                                      ? accountNameMap[matchedAcc.accountNameId]
                                      : null;
                              final accountName =
                                  nameObj?.accountName ?? '주식계좌';
                              final isForeign =
                                  matchedAcc?.isForeignCurrency ?? false;

                              final stock = stockItemMap[item.stockItemId];
                              final stockNameOnly =
                                  stock?.itemName ?? '알 수 없는 종목';
                              final stockCode = stock?.stockCode ?? '';
                              final displayName =
                                  stockCode.isNotEmpty
                                      ? '$stockNameOnly ($stockCode)'
                                      : stockNameOnly;

                              final itemBalance =
                                  item.quantity * item.currentPrice;
                              final avgPrice = item.averagePurchasePrice;

                              final lastItem = lastItems.firstWhereOrNull(
                                (prev) =>
                                    prev.accountId == item.accountId &&
                                    prev.stockItemId == item.stockItemId,
                              );
                              final lastBalance =
                                  lastItem != null
                                      ? lastItem.quantity *
                                          lastItem.currentPrice
                                      : 0.0;
                              final diffFromLastMonth =
                                  itemBalance - lastBalance;
                              final itemProfit =
                                  (itemBalance +
                                      item.totalPayout +
                                      item.totalWithdrawal) -
                                  item.principal;
                              final itemReturnRate =
                                  item.principal > 0
                                      ? (itemProfit / item.principal) * 100
                                      : 0.0;

                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.indigo.shade100,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap:
                                      () => DesktopMonthlyReturnRateChartDialog.show(
                                        context,
                                        titleText: '$displayName 월별 수익률 (%)',
                                        accountName: accountName,
                                        logoUrl: matchedAcc?.logoUrl,
                                        rateCalculator: (dialogRef, ym) {
                                          final monthItems =
                                              dialogRef
                                                  .watch(
                                                    monthlyStockBalanceProvider(
                                                      ym,
                                                    ),
                                                  )
                                                  .value ??
                                              [];
                                          final matchedItems = monthItems.where(
                                            (prev) =>
                                                prev.accountId ==
                                                    item.accountId &&
                                                prev.stockItemId ==
                                                    item.stockItemId,
                                          );
                                          final totalBal = matchedItems
                                              .fold<double>(
                                                0.0,
                                                (sum, prev) =>
                                                    sum +
                                                    (prev.quantity *
                                                        prev.currentPrice),
                                              );
                                          final totalPayout = matchedItems
                                              .fold<double>(
                                                0.0,
                                                (sum, prev) =>
                                                    sum + prev.totalPayout,
                                              );
                                          final totalWithdrawal = matchedItems
                                              .fold<double>(
                                                0.0,
                                                (sum, prev) =>
                                                    sum + prev.totalWithdrawal,
                                              );
                                          final totalPrin = matchedItems
                                              .fold<double>(
                                                0.0,
                                                (sum, prev) =>
                                                    sum + prev.principal,
                                              );
                                          if (totalPrin <= 0) return 0.0;
                                          final profit =
                                              (totalBal +
                                                  totalPayout +
                                                  totalWithdrawal) -
                                              totalPrin;
                                          return (profit / totalPrin) * 100;
                                        },
                                      ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                displayName,
                                                style:
                                                    AppTextStyles.titleMedium(
                                                      context,
                                                      color:
                                                          Colors
                                                              .indigo
                                                              .shade900,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            _buildAccountLogoAndName(
                                              context: context,
                                              logoUrl: matchedAcc?.logoUrl,
                                              accountName: accountName,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        JText(
                                          '수량: ${item.quantity.toCommaString()} · 평단가: ${avgPrice.toCurrency(isForeign: isForeign)} · 현재가: ${item.currentPrice.toCurrency(isForeign: isForeign)}',
                                          role: JTextRole.caption,
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                        Divider(
                                          height: 16,
                                          color: Colors.indigo.shade100,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '평가액',
                                              style: AppTextStyles.body(
                                                context,
                                                color: Colors.indigo.shade900,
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
                                                color: Colors.indigo.shade900,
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
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.indigo.shade50
                                                .withValues(alpha: 0.45),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: Colors.indigo.shade100,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              JText(
                                                '당월 인출: ${item.monthlyWithdrawal.toCurrency(isForeign: isForeign)}',
                                                role: JTextRole.caption,
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                              JText(
                                                '누적 인출: ${item.totalWithdrawal.toCurrency(isForeign: isForeign)}',
                                                role: JTextRole.caption,
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.indigo.shade50
                                                .withValues(alpha: 0.45),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: Colors.indigo.shade100,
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
                                        Divider(
                                          height: 16,
                                          color: Colors.indigo.shade100,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Text(
                                              '전월 대비: ',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                            JText(
                                              diffFromLastMonth
                                                  .toSignedCurrency(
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}