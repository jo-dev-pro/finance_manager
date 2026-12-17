import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_account_selector_header.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../models/account/account.dart';
import '../../../../models/stock/monthly_stock_balance.dart';
import '../../../../models/stock/stock_holding_item.dart';

class MobileTerminatedStockItemsScreen extends StatelessWidget {
  final String? currentAccountValue;
  final List<MobileMonthAccountSelectorItem> accountFilterItems;
  final List<StockHoldingItem> terminatedHoldings;
  final Map<String, String> stockNameMap;
  final Map<String, Account> accountMap;
  final Map<String, String> accountNameMap;
  final List<String> months;
  final Map<String, List<MonthlyStockBalance>> monthBalancesMap;
  final ValueChanged<String?> onAccountChanged;

  const MobileTerminatedStockItemsScreen({
    super.key,
    required this.currentAccountValue,
    required this.accountFilterItems,
    required this.terminatedHoldings,
    required this.stockNameMap,
    required this.accountMap,
    required this.accountNameMap,
    required this.months,
    required this.monthBalancesMap,
    required this.onAccountChanged,
  });

  (String closedMonth, MonthlyStockBalance? record, double? soldQty)
      _resolveClosedRecord(StockHoldingItem hi) {
    for (int i = 0; i < months.length; i++) {
      final ym = months[i];
      final list = monthBalancesMap[ym] ?? const [];
      for (final item in list) {
        if (item.accountId == hi.accountId &&
            item.stockItemId == hi.stockItemId &&
            (item.quantity * item.currentPrice) == 0 &&
            item.monthlyWithdrawal > 0) {
          double? prevQty;
          if (i + 1 < months.length) {
            final prevYm = months[i + 1];
            for (final prev in monthBalancesMap[prevYm] ?? const []) {
              if (prev.accountId == hi.accountId &&
                  prev.stockItemId == hi.stockItemId &&
                  prev.quantity > 0) {
                prevQty = prev.quantity;
                break;
              }
            }
          }
          return (ym, item, prevQty);
        }
      }
    }

    for (final ym in months) {
      final list = monthBalancesMap[ym] ?? const [];
      for (final item in list) {
        if (item.accountId == hi.accountId &&
            item.stockItemId == hi.stockItemId) {
          return (ym, item, null);
        }
      }
    }

    return ('-', null, null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(titleText: '해지 주식 종목 내역'),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3.0),
              child: MobileMonthAccountSelectorHeader(
                months: const [],
                currentMonth: '',
                onMonthChanged: (_) {},
                selectedAccountValue: currentAccountValue,
                accountItems: accountFilterItems,
                onAccountChanged: onAccountChanged,
              ),
            ),
            const SizedBox(height: 12),
            const MobileSectionTitle('해지 종목 상세'),
            Expanded(
              child: terminatedHoldings.isEmpty
                  ? Center(
                      child: Text(
                        '해지된 주식 종목이 없습니다.',
                        style: AppTextStyles.body(
                          context,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: terminatedHoldings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final hi = terminatedHoldings[index];
                        final stockName =
                            stockNameMap[hi.stockItemId] ?? '알 수 없는 종목';
                        final acc = accountMap[hi.accountId];
                        final isForeign = acc?.isForeignCurrency ?? false;
                        final logoUrl = acc?.logoUrl;
                        final accountName = acc != null
                            ? (accountNameMap[acc.accountNameId] ?? '계좌')
                            : '증권 계좌';

                        final (closedMonth, closedRecord, soldQty) =
                            _resolveClosedRecord(hi);
                        final principal = closedRecord?.principal ?? 0.0;
                        final totalWithdrawal =
                            closedRecord?.totalWithdrawal ?? 0.0;
                        final totalPayout = closedRecord?.totalPayout ?? 0.0;
                        final profit = (totalWithdrawal + totalPayout) - principal;
                        final returnRate =
                            principal > 0 ? (profit / principal) * 100 : 0.0;

                        final double? avgBuyPrice =
                            (soldQty != null && soldQty > 0 && principal > 0)
                                ? principal / soldQty
                                : null;
                        final double? avgSellPrice = (soldQty != null &&
                                soldQty > 0 &&
                                totalWithdrawal > 0)
                            ? totalWithdrawal / soldQty
                            : null;

                        String formatAmt(double value) =>
                            isForeign ? value.toUSD() : value.toWon();

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stockName,
                                  style: AppTextStyles.titleMedium(
                                    context,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          if (logoUrl != null &&
                                              logoUrl.isNotEmpty) ...[
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              child: Image.network(
                                                logoUrl,
                                                width: 18,
                                                height: 18,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                  Icons.account_balance,
                                                  size: 16,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                          ] else ...[
                                            const Icon(
                                              Icons.account_balance,
                                              size: 16,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 6),
                                          ],
                                          Expanded(
                                            child: Text(
                                              accountName,
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.grey.shade600,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.indigo.shade50,
                                        borderRadius: BorderRadius.circular(
                                          8,
                                        ),
                                      ),
                                      child: Text(
                                        '해지 $closedMonth',
                                        style: AppTextStyles.caption(
                                          context,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.indigo.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (avgBuyPrice != null ||
                                    avgSellPrice != null) ...[
                                  const SizedBox(height: 4),
                                  JText(
                                    '평균 매수가: ${avgBuyPrice != null ? formatAmt(avgBuyPrice) : '-'} · 평균 매도가: ${avgSellPrice != null ? formatAmt(avgSellPrice) : '-'}',
                                    role: JTextRole.caption,
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                                const Divider(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    JText(
                                      '투자금: ${formatAmt(principal)}',
                                      role: JTextRole.caption,
                                      style: AppTextStyles.caption(context),
                                    ),
                                    JText(
                                      '매도액: ${formatAmt(totalWithdrawal)}',
                                      role: JTextRole.caption,
                                      style: AppTextStyles.caption(context),
                                    ),
                                  ],
                                ),
                                if (totalPayout > 0) ...[
                                  const SizedBox(height: 4),
                                  JText(
                                    '배당금: ${formatAmt(totalPayout)}',
                                    role: JTextRole.caption,
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.teal.shade700,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '손익',
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        JText(
                                          profit.toSignedCurrency(
                                            isForeign: isForeign,
                                          ),
                                          role: JTextRole.number,
                                          signedValue: profit,
                                          style: AppTextStyles.number(
                                            context,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        JText(
                                          ' (${returnRate.toSignedPercent()})',
                                          role: JTextRole.caption,
                                          signedValue: returnRate,
                                          style: AppTextStyles.caption(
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
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}