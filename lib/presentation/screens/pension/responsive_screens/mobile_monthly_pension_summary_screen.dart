import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_account_selector_header.dart';
import '../../../../core/widgets/mobile/mobile_monthly_evaluation_summary_card.dart';
import '../../../../core/widgets/mobile/mobile_monthly_return_rate_chart_dialog.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_pension_account_balance.dart';
import '../../../../models/monthly_data/monthly_pension_balance.dart';
import '../../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../widgets/monthly_pension_account_summary_list.dart';

class MobileMonthlyPensionSummaryScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String? selectedAccountValue;
  final List<MobileMonthAccountSelectorItem> accountFilterItems;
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

  const MobileMonthlyPensionSummaryScreen({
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
                    color: Colors.grey.shade600,
                  ),
            ),
          )
        else
          Icon(Icons.account_balance, size: 14, color: Colors.grey.shade600),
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
      appBar: const MobileAppBar(titleText: '연금 월말평가'),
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
                title: '연금 월말평가',
                totalBalanceText: grandTotalBalance.round().toWon(),
                principalText: totalPensionPrincipal.round().toWon(),
                profitLoss: totalProfit.round(),
                profitRate: totalReturnRate,
                detailMetrics: [
                  MobileEvaluationMetric(
                    label: '현금잔액',
                    value: totalCashBalance.round().toWon(),
                  ),
                  MobileEvaluationMetric(
                    label: '당월 인출',
                    value: totalMonthlyWithdrawal.round().toWon(),
                  ),
                  MobileEvaluationMetric(
                    label: '누적 인출',
                    value: totalCumulativeWithdrawal.round().toWon(),
                  ),
                ],
                diffFromLastMonth: summaryDiffFromLastMonth.round(),
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('계좌별 현금 및 자금 요약'),
              MonthlyPensionAccountSummaryList(
                pensionAccounts: pensionAccounts,
                accountNameMap: accountNameMap,
                accountBalanceMap: accountBalanceMap,
                selectedAccountId: selectedAccountValue,
                targetMonth: currentMonth,
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('보유 상품별 월말 내역'),
              if (filteredPensionItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      '$currentMonth에 등록된 연금 월말 데이터가 없습니다.',
                      style: AppTextStyles.body(context, color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredPensionItems.length,
                  itemBuilder: (context, index) {
                    final balanceItem = filteredPensionItems[index];
                    final matchedAcc = accountMap[balanceItem.accountId];
                    final nameObj =
                        matchedAcc != null
                            ? accountNameMap[matchedAcc.accountNameId]
                            : null;
                    final accountName = nameObj?.accountName ?? '연금계좌';
                    final String displayName =
                        productMap[balanceItem.productId] ?? '알 수 없는 상품';
                    final lastBalanceItem = lastItems.firstWhereOrNull(
                      (item) =>
                          item.accountId == balanceItem.accountId &&
                          item.productId == balanceItem.productId,
                    );
                    final lastBalance = lastBalanceItem?.balance ?? 0.0;
                    final diffFromLastMonth = balanceItem.balance - lastBalance;
                    final double returnRate = balanceItem.returnRate;
                    final double monthlySale = balanceItem.monthlySale;
                    final double totalSale = balanceItem.totalSale;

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
                                final allBalances =
                                    dialogRef
                                        .watch(
                                          allMonthlyPensionBalancesProvider,
                                        )
                                        .value ??
                                    [];
                                final matchedItems = allBalances.where(
                                  (b) =>
                                      b.balanceItem.yearMonth == ym &&
                                      b.balanceItem.accountId ==
                                          balanceItem.accountId &&
                                      b.balanceItem.productId ==
                                          balanceItem.productId,
                                );
                                final totalBal = matchedItems.fold<double>(
                                  0.0,
                                  (sum, item) => sum + item.balanceItem.balance,
                                );
                                final totalPrin = matchedItems.fold<double>(
                                  0.0,
                                  (sum, item) =>
                                      sum + item.balanceItem.principal,
                                );
                                if (totalPrin <= 0) return 0.0;
                                return ((totalBal - totalPrin) / totalPrin) *
                                    100;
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
                                  if (balanceItem.purchaseDate != null &&
                                      balanceItem.purchaseDate!.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          '매수일: ${balanceItem.purchaseDate}',
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.indigo.shade600,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          softWrap: false,
                                        ),
                                      ),
                                    ),
                                  ],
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
                                    balanceItem.balance.toWon(),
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
                                    balanceItem.principal.toWon(),
                                    role: JTextRole.number,
                                    style: AppTextStyles.number(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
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
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: JText(
                                          '당월 매도: ${monthlySale.toWon()}',
                                          role: JTextRole.caption,
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.teal.shade700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: JText(
                                          '누적 매도: ${totalSale.toWon()}',
                                          role: JTextRole.caption,
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.teal.shade900,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 16, color: Colors.black12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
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
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Row(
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
                                            diffFromLastMonth.toSignedWon(),
                                            role: JTextRole.number,
                                            signedValue: diffFromLastMonth,
                                            style: AppTextStyles.number(
                                              context,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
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
