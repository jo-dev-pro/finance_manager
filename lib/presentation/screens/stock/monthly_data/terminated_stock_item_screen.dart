import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/monthly_data/monthly_stock_balance.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../../../../providers/stock/stock_holding_item_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';

class TerminatedStockItemsScreen extends ConsumerWidget {
  const TerminatedStockItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final months = ref.watch(availableYearMonthsProvider).value ?? [];
    final holdings = ref.watch(stockHoldingItemProvider).value ?? [];
    final stockItems = ref.watch(stockItemProvider).value ?? [];
    final accounts = ref.watch(accountProvider).value ?? [];
    final accountNames = ref.watch(accountNameProvider).value ?? [];

    final terminatedHoldings =
        holdings.where((hi) => !hi.isActive).toList();

    final stockNameMap = {
      for (final s in stockItems)
        if (s.id != null)
          s.id!: s.stockCode.isNotEmpty
              ? '${s.itemName} (${s.stockCode})'
              : s.itemName,
    };
    final accountMap = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };
    final accountNameMap = {
      for (final an in accountNames)
        if (an.id != null) an.id!: an.accountName,
    };

    final monthBalancesMap = <String, List<MonthlyStockBalance>>{
      for (final ym in months)
        ym: ref.watch(monthlyStockBalanceProvider(ym)).value ?? const [],
    };

    return Scaffold(
      appBar: const MainAppBar(titleText: '해지 주식 종목 내역'),
      body: MainConstrainedBox(
        child: terminatedHoldings.isEmpty
            ? const Center(child: Text('해지된 주식 종목이 없습니다.'))
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: terminatedHoldings.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final hi = terminatedHoldings[index];
                  final stockName =
                      stockNameMap[hi.stockItemId] ?? '알 수 없는 종목';
                  final acc = accountMap[hi.accountId];
                  final isForeign = acc?.isForeignCurrency ?? false;
                  final accLabel = acc != null
                      ? '${acc.financialInstitution} - ${accountNameMap[acc.accountNameId] ?? '계좌'}'
                      : '증권 계좌';

                  String closedMonth = '-';
                  MonthlyStockBalance? closedRecord;

                  for (final ym in months) {
                    final list = monthBalancesMap[ym] ?? const [];
                    for (final item in list) {
                      if (item.accountId == hi.accountId &&
                          item.stockItemId == hi.stockItemId &&
                          item.balance == 0 &&
                          item.monthlyWithdrawal > 0) {
                        closedRecord = item;
                        closedMonth = ym;
                        break;
                      }
                    }
                    if (closedRecord != null) break;
                  }

                  if (closedRecord == null) {
                    for (final ym in months) {
                      final list = monthBalancesMap[ym] ?? const [];
                      for (final item in list) {
                        if (item.accountId == hi.accountId &&
                            item.stockItemId == hi.stockItemId) {
                          closedRecord = item;
                          closedMonth = ym;
                          break;
                        }
                      }
                      if (closedRecord != null) break;
                    }
                  }

                  final principal = closedRecord?.principal ?? 0.0;
                  final totalWithdrawal = closedRecord?.totalWithdrawal ?? 0.0;
                  final totalPayout = closedRecord?.totalPayout ?? 0.0;
                  final profit = (totalWithdrawal + totalPayout) - principal;
                  final returnRate =
                      principal > 0 ? (profit / principal) * 100 : 0.0;

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  stockName,
                                  style: const TextStyle(
                                    fontSize: 15,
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
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '해지월: $closedMonth',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            accLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '누적투자금: ${principal.toCurrency(isForeign: isForeign)}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              Text(
                                '누적매도액: ${totalWithdrawal.toCurrency(isForeign: isForeign)}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                          if (totalPayout > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              '누적배당금: ${totalPayout.toCurrency(isForeign: isForeign)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.teal.shade700,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '해지 시점 손익',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  profit.toSignedCurrencyText(
                                    isForeign: isForeign,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  returnRate.toSignedPercentText(
                                    withParentheses: true,
                                    style: const TextStyle(
                                      fontSize: 12,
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
    );
  }
}