import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/month_account_selector_header.dart';
import '../../../../models/monthly_data/monthly_stock_balance.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../../../../providers/stock/stock_holding_item_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';

class TerminatedStockItemsScreen extends ConsumerStatefulWidget {
  const TerminatedStockItemsScreen({super.key});

  @override
  ConsumerState<TerminatedStockItemsScreen> createState() =>
      _TerminatedStockItemsScreenState();
}

class _TerminatedStockItemsScreenState
    extends ConsumerState<TerminatedStockItemsScreen> {
  String? _selectedAccountId;

  @override
  Widget build(BuildContext context) {
    final months = ref.watch(availableYearMonthsProvider).value ?? [];
    final holdings = ref.watch(stockHoldingItemProvider).value ?? [];
    final stockItems = ref.watch(stockItemProvider).value ?? [];
    final accounts = ref.watch(accountProvider).value ?? [];
    final accountNames = ref.watch(accountNameProvider).value ?? [];

    final stockAccounts =
        accounts
            .where((a) => a.accountType.trim() == '증권' && a.status == '활동')
            .toList();

    final isValidAccountId =
        _selectedAccountId == null ||
        stockAccounts.any((acc) => acc.id == _selectedAccountId);
    final currentAccountValue = isValidAccountId ? _selectedAccountId : null;

    final accountNameMap = {
      for (final an in accountNames)
        if (an.id != null) an.id!: an.accountName,
    };

    final accountFilterItems =
        stockAccounts.map((acc) {
          final accId = acc.id ?? '';
          final accName = accountNameMap[acc.accountNameId] ?? '계좌';
          final label =
              acc.financialInstitution.isNotEmpty
                  ? '${acc.financialInstitution} - $accName'
                  : accName;
          return MonthAccountSelectorItem(
            value: accId,
            label: label,
            logoUrl: acc.logoUrl,
          );
        }).toList();

    final terminatedHoldings =
        holdings.where((hi) {
          if (hi.isActive) return false;
          if (currentAccountValue != null &&
              hi.accountId != currentAccountValue) {
            return false;
          }
          return true;
        }).toList();

    // 1번째 줄: 종목명만 표시 (코드 제외)
    final stockNameMap = {
      for (final s in stockItems)
        if (s.id != null) s.id!: s.itemName,
    };
    final accountMap = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };

    final monthBalancesMap = <String, List<MonthlyStockBalance>>{
      for (final ym in months)
        ym: ref.watch(monthlyStockBalanceProvider(ym)).value ?? const [],
    };

    return Scaffold(
      appBar: const MainAppBar(titleText: '해지 주식 종목 내역'),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3.0),
              child: MonthAccountSelectorHeader(
                months: const [],
                currentMonth: '',
                onMonthChanged: (_) {},
                selectedAccountValue: currentAccountValue,
                accountItems: accountFilterItems,
                onAccountChanged: (val) {
                  setState(() {
                    _selectedAccountId = val;
                  });
                },
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child:
                  terminatedHoldings.isEmpty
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
                          // 2번째 줄: 계좌명만 표시 (' - ' 및 금융기관명 텍스트 제거)
                          final accountName =
                              acc != null
                                  ? (accountNameMap[acc.accountNameId] ?? '계좌')
                                  : '증권 계좌';

                          String closedMonth = '-';
                          MonthlyStockBalance? closedRecord;

                          for (final ym in months) {
                            final list = monthBalancesMap[ym] ?? const [];
                            for (final item in list) {
                              if (item.accountId == hi.accountId &&
                                  item.stockItemId == hi.stockItemId &&
                                  (item.quantity * item.currentPrice) == 0 &&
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
                          final totalWithdrawal =
                              closedRecord?.totalWithdrawal ?? 0.0;
                          final totalPayout = closedRecord?.totalPayout ?? 0.0;
                          final profit =
                              (totalWithdrawal + totalPayout) - principal;
                          final returnRate =
                              principal > 0 ? (profit / principal) * 100 : 0.0;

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
                                  // 1번째 줄: 종목명만 표시
                                  Text(
                                    stockName,
                                    style: AppTextStyles.titleMedium(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ).copyWith(fontSize: 15),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  // 2번째 줄: [금융기관 로고 + 계좌명] ... [해지 YYYY-MM]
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
                                                  errorBuilder:
                                                      (
                                                        _,
                                                        __,
                                                        ___,
                                                      ) => const Icon(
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
                                          borderRadius: BorderRadius.circular(8),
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
                                            ).copyWith(fontSize: 14),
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