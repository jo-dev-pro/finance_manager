import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../../core/widgets/desktop/desktop_monthly_evaluation_summary_card.dart';
import '../../../../core/widgets/desktop/desktop_monthly_return_rate_chart_dialog.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_pension_account_balance.dart';
import '../../../../models/monthly_data/monthly_pension_balance.dart';
import '../../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../widgets/monthly_pension_account_summary_list.dart';

class DesktopMonthlyPensionSummaryScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String? selectedAccountValue;
  final List<DesktopMonthAccountSelectorItem> accountFilterItems;
  final List<Account> pensionAccounts;
  final Map<String?, AccountName> accountNameMap;
  final Map<String, MonthlyPensionAccountBalance> accountBalanceMap;
  final Map<String, Account> accountMap;
  final Map<String, String> productMap;
  final List<MonthlyPensionBalance> filteredPensionItems;
  final List<MonthlyPensionBalance> lastItems;
  final double grandTotalBalance;
  final double totalPensionPrincipal;
  final double totalProfit;
  final double totalReturnRate;
  final double totalCashBalance;
  final double totalMonthlyWithdrawal;
  final double totalCumulativeWithdrawal;
  final double summaryDiffFromLastMonth;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<String?> onAccountChanged;

  const DesktopMonthlyPensionSummaryScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.selectedAccountValue,
    required this.accountFilterItems,
    required this.pensionAccounts,
    required this.accountNameMap,
    required this.accountBalanceMap,
    required this.accountMap,
    required this.productMap,
    required this.filteredPensionItems,
    required this.lastItems,
    required this.grandTotalBalance,
    required this.totalPensionPrincipal,
    required this.totalProfit,
    required this.totalReturnRate,
    required this.totalCashBalance,
    required this.totalMonthlyWithdrawal,
    required this.totalCumulativeWithdrawal,
    required this.summaryDiffFromLastMonth,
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
              width: 16,
              height: 16,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Icon(
                    Icons.account_balance,
                    size: 14,
                    color: Colors.indigo.shade600,
                  ),
            ),
          )
        else
          Icon(Icons.account_balance, size: 14, color: Colors.indigo.shade600),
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
      appBar: const DesktopAppBar(titleText: '연금 월말평가'),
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
                      '상품 ${filteredPensionItems.length}건',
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
                title: '연금 월말평가',
                totalBalanceText: grandTotalBalance.round().toWon(),
                principalText: totalPensionPrincipal.round().toWon(),
                profitLoss: totalProfit.round(),
                profitRate: totalReturnRate,
                detailMetrics: [
                  DesktopEvaluationMetric(
                    label: '현금잔액',
                    value: totalCashBalance.round().toWon(),
                  ),
                  DesktopEvaluationMetric(
                    label: '당월 인출',
                    value: totalMonthlyWithdrawal.round().toWon(),
                  ),
                  DesktopEvaluationMetric(
                    label: '누적 인출',
                    value: totalCumulativeWithdrawal.round().toWon(),
                  ),
                ],
                diffFromLastMonth: summaryDiffFromLastMonth.round(),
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
                          child: MonthlyPensionAccountSummaryList(
                            pensionAccounts: pensionAccounts,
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
                        const DesktopSectionTitle('보유 상품별 월말 내역'),
                        if (filteredPensionItems.isEmpty)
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
                                '$currentMonth에 등록된 연금 월말 데이터가 없습니다.',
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
                            itemCount: filteredPensionItems.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final balanceItem = filteredPensionItems[index];
                              final matchedAcc =
                                  accountMap[balanceItem.accountId];
                              final nameObj =
                                  matchedAcc != null
                                      ? accountNameMap[matchedAcc.accountNameId]
                                      : null;
                              final accountName =
                                  nameObj?.accountName ?? '연금계좌';
                              final String displayName =
                                  productMap[balanceItem.productId] ??
                                  '알 수 없는 상품';
                              final lastBalanceItem = lastItems
                                  .firstWhereOrNull(
                                    (item) =>
                                        item.accountId ==
                                            balanceItem.accountId &&
                                        item.productId == balanceItem.productId,
                                  );
                              final lastBalance =
                                  lastBalanceItem?.balance ?? 0.0;
                              final diffFromLastMonth =
                                  balanceItem.balance - lastBalance;
                              final double returnRate = balanceItem.returnRate;
                              final double monthlySale =
                                  balanceItem.monthlySale;
                              final double totalSale = balanceItem.totalSale;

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
                                          final allBalances =
                                              dialogRef
                                                  .watch(
                                                    allMonthlyPensionBalancesProvider,
                                                  )
                                                  .value ??
                                              [];
                                          final matchedItems = allBalances
                                              .where(
                                                (b) =>
                                                    b.balanceItem.yearMonth ==
                                                        ym &&
                                                    b.balanceItem.accountId ==
                                                        balanceItem.accountId &&
                                                    b.balanceItem.productId ==
                                                        balanceItem.productId,
                                              );
                                          final totalBal = matchedItems
                                              .fold<double>(
                                                0.0,
                                                (sum, item) =>
                                                    sum +
                                                    item.balanceItem.balance,
                                              );
                                          final totalPrin = matchedItems
                                              .fold<double>(
                                                0.0,
                                                (sum, item) =>
                                                    sum +
                                                    item.balanceItem.principal,
                                              );
                                          if (totalPrin <= 0) return 0.0;
                                          return ((totalBal - totalPrin) /
                                                  totalPrin) *
                                              100;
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
                                            if (balanceItem.purchaseDate !=
                                                    null &&
                                                balanceItem
                                                    .purchaseDate!
                                                    .isNotEmpty) ...[
                                              const SizedBox(width: 12),
                                              Text(
                                                '매수일: ${balanceItem.purchaseDate}',
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.indigo.shade600,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ],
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
                                              balanceItem.balance.toWon(),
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
                                              balanceItem.principal.toWon(),
                                              role: JTextRole.number,
                                              style: AppTextStyles.number(
                                                context,
                                                color: Colors.grey.shade700,
                                              ),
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
                                                '당월 매도: ${monthlySale.toWon()}',
                                                role: JTextRole.caption,
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.teal.shade700,
                                                ),
                                              ),
                                              JText(
                                                '누적 매도: ${totalSale.toWon()}',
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
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  '수익률: ',
                                                  style: AppTextStyles.caption(
                                                    context,
                                                    color: Colors.grey.shade700,
                                                  ),
                                                ),
                                                JText(
                                                  returnRate.toSignedPercent(),
                                                  role: JTextRole.number,
                                                  signedValue: returnRate,
                                                  style: AppTextStyles.number(
                                                    context,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                JText(
                                                  '(연환산: ${balanceItem.annualizedReturnRate.toSignedPercent()})',
                                                  role: JTextRole.caption,
                                                  style: AppTextStyles.caption(
                                                    context,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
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
                                                      .toSignedWon(),
                                                  role: JTextRole.number,
                                                  signedValue:
                                                      diffFromLastMonth,
                                                  style: AppTextStyles.number(
                                                    context,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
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
