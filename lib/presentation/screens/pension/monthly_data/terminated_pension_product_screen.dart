import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/monthly_data/monthly_pension_balance.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../../../../providers/pension/pension_holding_product_provider.dart';
import '../../../../providers/pension/pension_product_provider.dart';

class TerminatedPensionProductsScreen extends ConsumerStatefulWidget {
  const TerminatedPensionProductsScreen({super.key});

  @override
  ConsumerState<TerminatedPensionProductsScreen> createState() =>
      _TerminatedPensionProductsScreenState();
}

class _TerminatedPensionProductsScreenState
    extends ConsumerState<TerminatedPensionProductsScreen> {
  String? _selectedAccountId;

  @override
  Widget build(BuildContext context) {
    final months = ref.watch(availableYearMonthsProvider).value ?? [];
    final holdings = ref.watch(pensionHoldingProductProvider).value ?? [];
    final products = ref.watch(pensionProductProvider).value ?? [];
    final accounts = ref.watch(accountProvider).value ?? [];
    final accountNames = ref.watch(accountNameProvider).value ?? [];

    final pensionAccounts =
        accounts
            .where(
              (a) =>
                  (a.accountType.trim().contains('연금') ||
                      a.accountType.trim().contains('IRP') ||
                      a.accountType.trim().contains('DC')) &&
                  a.status == '활동',
            )
            .toList();

    final isValidAccountId =
        _selectedAccountId == null ||
        pensionAccounts.any((acc) => acc.id == _selectedAccountId);
    final currentAccountValue = isValidAccountId ? _selectedAccountId : null;

    final accountNameMap = {
      for (final an in accountNames)
        if (an.id != null) an.id!: an.accountName,
    };

    final terminatedHoldings =
        holdings.where((hp) {
          if (hp.isActive) return false;
          if (currentAccountValue != null &&
              hp.accountId != currentAccountValue) {
            return false;
          }
          return true;
        }).toList();

    final productNameMap = {
      for (final p in products)
        if (p.id != null) p.id!: p.productName,
    };
    final accountMap = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };

    final monthBalancesMap = <String, List<MonthlyPensionBalance>>{
      for (final ym in months)
        ym: ref.watch(monthlyPensionBalanceProvider(ym)).value ?? const [],
    };

    return Scaffold(
      appBar: const MainAppBar(titleText: '해지 연금 상품 내역'),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
              child: DropdownButtonFormField<String?>(
                initialValue: currentAccountValue,
                decoration: const InputDecoration(
                  labelText: '계좌 선택',
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('전체 계좌'),
                  ),
                  ...pensionAccounts.map((acc) {
                    final accId = acc.id ?? '';
                    final accName = accountNameMap[acc.accountNameId] ?? '계좌';
                    final label =
                        acc.financialInstitution.isNotEmpty
                            ? '${acc.financialInstitution} - $accName'
                            : accName;

                    return DropdownMenuItem<String?>(
                      value: accId,
                      child: Row(
                        children: [
                          if (acc.logoUrl != null &&
                              acc.logoUrl!.isNotEmpty) ...[
                            ClipOval(
                              child: Image.network(
                                acc.logoUrl!,
                                width: 20,
                                height: 20,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) => const Icon(
                                      Icons.account_balance,
                                      size: 16,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedAccountId = val;
                  });
                },
              ),
            ),
            Expanded(
              child:
                  terminatedHoldings.isEmpty
                      ? const Center(child: Text('해지된 연금 상품이 없습니다.'))
                      : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: terminatedHoldings.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final hp = terminatedHoldings[index];
                          final productName =
                              productNameMap[hp.productId] ?? '알 수 없는 상품';
                          final acc = accountMap[hp.accountId];
                          final accLabel =
                              acc != null
                                  ? '${acc.financialInstitution} - ${accountNameMap[acc.accountNameId] ?? '계좌'}'
                                  : '연금 계좌';

                          String closedMonth = '-';
                          MonthlyPensionBalance? closedRecord;

                          // 평가액이 0이 되면서 당월매도액(monthlySale > 0)이 발생한 월을 해지월로 탐색
                          for (final ym in months) {
                            final list = monthBalancesMap[ym] ?? const [];
                            for (final item in list) {
                              if (item.accountId == hp.accountId &&
                                  item.productId == hp.productId &&
                                  item.balance == 0 &&
                                  item.monthlySale > 0) {
                                closedRecord = item;
                                closedMonth = ym;
                                break;
                              }
                            }
                            if (closedRecord != null) break;
                          }

                          // 만약 balance == 0 && monthlySale > 0 조건의 기록이 없다면 마지막 기록으로 폴백
                          if (closedRecord == null) {
                            for (final ym in months) {
                              final list = monthBalancesMap[ym] ?? const [];
                              for (final item in list) {
                                if (item.accountId == hp.accountId &&
                                    item.productId == hp.productId) {
                                  closedRecord = item;
                                  closedMonth = ym;
                                  break;
                                }
                              }
                              if (closedRecord != null) break;
                            }
                          }

                          final principal = closedRecord?.principal ?? 0.0;
                          final totalSale = closedRecord?.totalSale ?? 0.0;
                          final profit = totalSale - principal;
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          productName,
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '누적원금: ${principal.toWon()}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      Text(
                                        '누적매도액: ${totalSale.toWon()}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                          profit.toSignedPriceText(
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
          ],
        ),
      ),
    );
  }
}