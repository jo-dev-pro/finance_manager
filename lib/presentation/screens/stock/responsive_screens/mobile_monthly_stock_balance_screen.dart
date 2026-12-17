import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_edit_delete_button.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_monthly_account_seletor_header.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/stock/monthly_stock_balance.dart';
import '../../../../models/stock/stock_item.dart';

class MobileMonthlyStockBalanceScreen extends StatelessWidget {
  final List<String> months;
  final String activeCurrentMonth;
  final String? currentDropdownValue;
  final List<MobileMonthAccountSelectorItem> accountFilterItems;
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

  const MobileMonthlyStockBalanceScreen({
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
    return Scaffold(
      appBar: MobileAppBar(
        titleText: '월말주식',
        actions: [
          if (onAddTrade != null)
            IconButton(
              onPressed: onAddTrade,
              icon: const Icon(Icons.price_change_outlined),
              color: context.primaryColor,
              tooltip: '매매단가 입력',
            ),
          IconButton(
            onPressed: onAdd,
            icon: const Icon(Icons.playlist_add),
            color: context.primaryColor,
          ),
        ],
      ),
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MobileMonthAccountSelectorHeader(
                months: months,
                currentMonth: activeCurrentMonth,
                onMonthChanged: onMonthChanged,
                selectedAccountValue: currentDropdownValue,
                accountItems: accountFilterItems,
                onAccountChanged: onAccountChanged,
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('등록된 월말 입력 내역'),
              if (filteredItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      '$activeCurrentMonth에 조건에 해당하는 월말 데이터가 없습니다.',
                      style: AppTextStyles.body(context, color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    final matchedAcc = accountMap[item.accountId];
                    final nameObj =
                        matchedAcc != null
                            ? accountNameMap[matchedAcc.accountNameId]
                            : null;
                    final accountName = nameObj?.accountName ?? '주식계좌';

                    final isOverseasAccount =
                        matchedAcc?.isForeignCurrency ?? false;

                    final stock = stockItemMap[item.stockItemId];
                    final stockNameOnly = stock?.itemName ?? '알 수 없는 종목';
                    final stockCode = stock?.stockCode ?? '';
                    final displayName =
                        stockCode.isNotEmpty
                            ? '$stockNameOnly ($stockCode)'
                            : stockNameOnly;
                    final logoUrl = matchedAcc?.logoUrl;

                    final itemBalance = item.quantity * item.currentPrice;
                    final avgPrice = item.averagePurchasePrice;

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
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
                                    children: [
                                      if (logoUrl != null &&
                                          logoUrl.isNotEmpty) ...[
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: const BoxDecoration(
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
                                                  ) => const Icon(
                                                    Icons.account_balance,
                                                    size: 15,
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
                                            color: Colors.grey.shade600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                JText(
                                  isOverseasAccount
                                      ? itemBalance.toUSD()
                                      : itemBalance.toWon(),
                                  role: JTextRole.number,
                                  style: AppTextStyles.number(
                                    context,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (onTradeTap != null) ...[
                                      TextButton.icon(
                                        onPressed: () => onTradeTap!(item),
                                        icon: const Icon(
                                          Icons.price_change_outlined,
                                          size: 15,
                                        ),
                                        label: const Text('단가'),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 4,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          foregroundColor:
                                              Colors.indigo.shade700,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                    ],
                                    MobileEditDeleteButtons(
                                      onEdit: () => onEdit(item),
                                      onDelete:
                                          () => onDelete(item, displayName),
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
            ],
          ),
        ),
      ),
    );
  }
}