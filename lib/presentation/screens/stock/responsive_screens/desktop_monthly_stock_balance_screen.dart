import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_monthly_account_seletor_header.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/stock/monthly_stock_balance.dart';
import '../../../../models/stock/stock_item.dart';

class DesktopMonthlyStockBalanceScreen extends StatelessWidget {
  final List<String> months;
  final String activeCurrentMonth;
  final String? currentDropdownValue;
  final List<DesktopMonthAccountSelectorItem> accountFilterItems;
  final List<MonthlyStockBalance> filteredItems;
  final Map<String, Account> accountMap;
  final Map<String?, AccountName> accountNameMap;
  final Map<String, StockItem> stockItemMap;
  final VoidCallback onAdd;
  final VoidCallback? onAddTrade;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<String?> onAccountChanged;
  final ValueChanged<MonthlyStockBalance> onEdit;
  final void Function(MonthlyStockBalance item, String displayName) onDelete;
  final ValueChanged<MonthlyStockBalance>? onTradeTap;

  const DesktopMonthlyStockBalanceScreen({
    super.key,
    required this.months,
    required this.activeCurrentMonth,
    required this.currentDropdownValue,
    required this.accountFilterItems,
    required this.filteredItems,
    required this.accountMap,
    required this.accountNameMap,
    required this.stockItemMap,
    required this.onAdd,
    this.onAddTrade,
    required this.onMonthChanged,
    required this.onAccountChanged,
    required this.onEdit,
    required this.onDelete,
    this.onTradeTap,
  });

  @override
  Widget build(BuildContext context) {
    double krwTotalBalance = 0;
    double usdTotalBalance = 0;
    for (final item in filteredItems) {
      final matchedAcc = accountMap[item.accountId];
      final isOverseas = matchedAcc?.isForeignCurrency ?? false;
      final bal = item.quantity * item.currentPrice;
      if (isOverseas) {
        usdTotalBalance += bal;
      } else {
        krwTotalBalance += bal;
      }
    }

    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '월말주식',
        actions: [
          if (onAddTrade != null) ...[
            OutlinedButton.icon(
              onPressed: onAddTrade,
              icon: const Icon(Icons.price_change_outlined, size: 18),
              label: Text(
                '매매단가',
                style: AppTextStyles.body(context, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
          ],
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.playlist_add),
            label: Text(
              '월말입력',
              style: AppTextStyles.body(context, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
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
                        currentMonth: activeCurrentMonth,
                        onMonthChanged: onMonthChanged,
                        selectedAccountValue: currentDropdownValue,
                        accountItems: accountFilterItems,
                        onAccountChanged: onAccountChanged,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '총 ${filteredItems.length}건',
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
                        const DesktopSectionTitle('월말 입력 요약'),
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
                                '기준월',
                                style: AppTextStyles.caption(
                                  context,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activeCurrentMonth,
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
                                    '원화 평가합계',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  JText(
                                    krwTotalBalance.toWon(),
                                    role: JTextRole.number,
                                    style: AppTextStyles.number(
                                      context,
                                      color: Colors.indigo.shade900,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              if (usdTotalBalance > 0) ...[
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '외화 평가합계',
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    JText(
                                      usdTotalBalance.toUSD(),
                                      role: JTextRole.number,
                                      style: AppTextStyles.number(
                                        context,
                                        color: Colors.indigo.shade900,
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
                        const DesktopSectionTitle('등록된 월말 입력 내역'),
                        if (filteredItems.isEmpty)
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
                                '$activeCurrentMonth에 조건에 해당하는 월말 데이터가 없습니다.',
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
                            itemCount: filteredItems.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              final matchedAcc = accountMap[item.accountId];
                              final nameObj =
                                  matchedAcc != null
                                      ? accountNameMap[matchedAcc.accountNameId]
                                      : null;
                              final accountName =
                                  nameObj?.accountName ?? '주식계좌';

                              final isOverseasAccount =
                                  matchedAcc?.isForeignCurrency ?? false;

                              final stock = stockItemMap[item.stockItemId];
                              final stockNameOnly =
                                  stock?.itemName ?? '알 수 없는 종목';
                              final stockCode = stock?.stockCode ?? '';
                              final displayName =
                                  stockCode.isNotEmpty
                                      ? '$stockNameOnly ($stockCode)'
                                      : stockNameOnly;
                              final logoUrl = matchedAcc?.logoUrl;

                              final itemBalance =
                                  item.quantity * item.currentPrice;
                              final avgPrice = item.averagePurchasePrice;

                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.indigo.shade100,
                                  ),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayName,
                                            style: AppTextStyles.titleMedium(
                                              context,
                                              color: Colors.indigo.shade900,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              if (logoUrl != null &&
                                                  logoUrl.isNotEmpty) ...[
                                                Container(
                                                  width: 20,
                                                  height: 20,
                                                  decoration:
                                                      const BoxDecoration(
                                                        shape: BoxShape.circle,
                                                      ),
                                                  child: ClipOval(
                                                    child: Image.network(
                                                      logoUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) => Icon(
                                                            Icons
                                                                .account_balance,
                                                            size: 15,
                                                            color:
                                                                Colors
                                                                    .indigo
                                                                    .shade600,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                              ],
                                              Flexible(
                                                child: Text(
                                                  accountName,
                                                  style: AppTextStyles.caption(
                                                    context,
                                                    color:
                                                        Colors.indigo.shade800,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          JText(
                                            '수량: ${item.quantity.toCommaString()}주 · 평단가: ${isOverseasAccount ? avgPrice.toUSD() : avgPrice.toWon()} · 현재가: ${isOverseasAccount ? item.currentPrice.toUSD() : item.currentPrice.toWon()}',
                                            role: JTextRole.caption,
                                            style: AppTextStyles.caption(
                                              context,
                                              color: Colors.grey.shade700,
                                            ),
                                            maxLines: 1,
                                            overflow: true,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        JText(
                                          isOverseasAccount
                                              ? itemBalance.toUSD()
                                              : itemBalance.toWon(),
                                          role: JTextRole.number,
                                          style: AppTextStyles.number(
                                            context,
                                            color: Colors.indigo.shade900,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (onTradeTap != null) ...[
                                              TextButton.icon(
                                                onPressed:
                                                    () => onTradeTap!(item),
                                                icon: const Icon(
                                                  Icons.price_change_outlined,
                                                  size: 15,
                                                ),
                                                label: const Text('단가'),
                                                style: TextButton.styleFrom(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  foregroundColor:
                                                      Colors.indigo.shade700,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                            ],
                                            DesktopEditDeleteButtons(
                                              onEdit: () => onEdit(item),
                                              onDelete:
                                                  () => onDelete(
                                                    item,
                                                    displayName,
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