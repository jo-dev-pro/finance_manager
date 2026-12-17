import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/stock/monthly_stock_balance.dart';
import '../../../../models/stock/stock_holding_item.dart';

class DesktopTerminatedStockItemsScreen extends StatelessWidget {
  final String? currentAccountValue;
  final List<DesktopMonthAccountSelectorItem> accountFilterItems;
  final List<StockHoldingItem> terminatedHoldings;
  final Map<String, String> stockNameMap;
  final Map<String, Account> accountMap;
  final Map<String, String> accountNameMap;
  final List<String> months;
  final Map<String, List<MonthlyStockBalance>> monthBalancesMap;
  final ValueChanged<String?> onAccountChanged;

  const DesktopTerminatedStockItemsScreen({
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
    final rows = terminatedHoldings.map((hi) {
      final stockName = stockNameMap[hi.stockItemId] ?? '알 수 없는 종목';
      final acc = accountMap[hi.accountId];
      final isForeign = acc?.isForeignCurrency ?? false;
      final logoUrl = acc?.logoUrl;
      final accountName =
          acc != null ? (accountNameMap[acc.accountNameId] ?? '계좌') : '증권 계좌';

      final (closedMonth, closedRecord, soldQty) = _resolveClosedRecord(hi);
      final principal = closedRecord?.principal ?? 0.0;
      final totalWithdrawal = closedRecord?.totalWithdrawal ?? 0.0;
      final totalPayout = closedRecord?.totalPayout ?? 0.0;
      final profit = (totalWithdrawal + totalPayout) - principal;
      final returnRate = principal > 0 ? (profit / principal) * 100 : 0.0;

      final double? avgBuyPrice =
          (soldQty != null && soldQty > 0 && principal > 0)
              ? principal / soldQty
              : null;
      final double? avgSellPrice =
          (soldQty != null && soldQty > 0 && totalWithdrawal > 0)
              ? totalWithdrawal / soldQty
              : null;

      return _TerminatedStockRowData(
        stockName: stockName,
        accountName: accountName,
        logoUrl: logoUrl,
        isForeign: isForeign,
        closedMonth: closedMonth,
        principal: principal,
        totalWithdrawal: totalWithdrawal,
        totalPayout: totalPayout,
        profit: profit,
        returnRate: returnRate,
        avgBuyPrice: avgBuyPrice,
        avgSellPrice: avgSellPrice,
      );
    }).toList();

    final krwTotalProfit = rows
        .where((r) => !r.isForeign)
        .fold<double>(0.0, (sum, r) => sum + r.profit);
    final usdTotalProfit = rows
        .where((r) => r.isForeign)
        .fold<double>(0.0, (sum, r) => sum + r.profit);

    return Scaffold(
      appBar: const DesktopAppBar(titleText: '해지 주식 종목 내역'),
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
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
                        months: const [],
                        currentMonth: '',
                        onMonthChanged: (_) {},
                        selectedAccountValue: currentAccountValue,
                        accountItems: accountFilterItems,
                        onAccountChanged: onAccountChanged,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '해지 ${rows.length}종목',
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const DesktopSectionTitle('해지 손익 요약'),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '해지 종목 수',
                                style: AppTextStyles.caption(
                                  context,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${rows.length}건',
                                style: AppTextStyles.titleMedium(
                                  context,
                                  color: Colors.indigo.shade900,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Divider(
                                height: 20,
                                color: Colors.indigo.shade100,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '원화 실현손익',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  JText(
                                    krwTotalProfit.toSignedWon(),
                                    role: JTextRole.number,
                                    signedValue: krwTotalProfit,
                                    style: AppTextStyles.number(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              if (rows.any((r) => r.isForeign)) ...[
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '외화 실현손익',
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    JText(
                                      '${usdTotalProfit > 0 ? '+' : ''}${usdTotalProfit.toUSD()}',
                                      role: JTextRole.number,
                                      signedValue: usdTotalProfit,
                                      style: AppTextStyles.number(
                                        context,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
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
                        const DesktopSectionTitle('해지 종목 상세'),
                        if (rows.isEmpty)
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
                                '해지된 주식 종목이 없습니다.',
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
                            itemCount: rows.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final row = rows[index];
                              String formatAmt(double value) => row.isForeign
                                  ? value.toUSD()
                                  : value.toWon();

                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.indigo.shade100,
                                  ),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            row.stockName,
                                            style: AppTextStyles.titleMedium(
                                              context,
                                              color: Colors.indigo.shade900,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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
                                            '해지 ${row.closedMonth}',
                                            style: AppTextStyles.caption(
                                              context,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.indigo.shade900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        if (row.logoUrl != null &&
                                            row.logoUrl!.isNotEmpty) ...[
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            child: Image.network(
                                              row.logoUrl!,
                                              width: 18,
                                              height: 18,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Icon(
                                                Icons.account_balance,
                                                size: 16,
                                                color: Colors.indigo.shade600,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ] else ...[
                                          Icon(
                                            Icons.account_balance,
                                            size: 16,
                                            color: Colors.indigo.shade600,
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            row.accountName,
                                            style: AppTextStyles.caption(
                                              context,
                                              color: Colors.indigo.shade800,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (row.avgBuyPrice != null ||
                                        row.avgSellPrice != null) ...[
                                      const SizedBox(height: 4),
                                      JText(
                                        '평균 매수가: ${row.avgBuyPrice != null ? formatAmt(row.avgBuyPrice!) : '-'} · 평균 매도가: ${row.avgSellPrice != null ? formatAmt(row.avgSellPrice!) : '-'}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                    Divider(
                                      height: 16,
                                      color: Colors.indigo.shade100,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        JText(
                                          '투자금: ${formatAmt(row.principal)}',
                                          role: JTextRole.caption,
                                          style: AppTextStyles.caption(context),
                                        ),
                                        JText(
                                          '매도액: ${formatAmt(row.totalWithdrawal)}',
                                          role: JTextRole.caption,
                                          style: AppTextStyles.caption(context),
                                        ),
                                      ],
                                    ),
                                    if (row.totalPayout > 0) ...[
                                      const SizedBox(height: 4),
                                      JText(
                                        '배당금: ${formatAmt(row.totalPayout)}',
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
                                              row.profit.toSignedCurrency(
                                                isForeign: row.isForeign,
                                              ),
                                              role: JTextRole.number,
                                              signedValue: row.profit,
                                              style: AppTextStyles.number(
                                                context,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            JText(
                                              ' (${row.returnRate.toSignedPercent()})',
                                              role: JTextRole.caption,
                                              signedValue: row.returnRate,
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

class _TerminatedStockRowData {
  final String stockName;
  final String accountName;
  final String? logoUrl;
  final bool isForeign;
  final String closedMonth;
  final double principal;
  final double totalWithdrawal;
  final double totalPayout;
  final double profit;
  final double returnRate;
  final double? avgBuyPrice;
  final double? avgSellPrice;

  const _TerminatedStockRowData({
    required this.stockName,
    required this.accountName,
    required this.logoUrl,
    required this.isForeign,
    required this.closedMonth,
    required this.principal,
    required this.totalWithdrawal,
    required this.totalPayout,
    required this.profit,
    required this.returnRate,
    this.avgBuyPrice,
    this.avgSellPrice,
  });
}