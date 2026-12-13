import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/stock/stock_holding_item.dart';
import '../../../../models/stock/stock_item.dart';

class DesktopStockHoldingItemScreen extends StatelessWidget {
  final bool hasAnyItems;
  final String? selectedAccountId;
  final List<Account> targetAccounts;
  final Map<String?, AccountName> accountNameMap;
  final Map<String, Account> accountMap;
  final Map<String, StockItem> stockMap;
  final List<StockHoldingItem> sortedItems;
  final ValueChanged<String?> onAccountChanged;
  final VoidCallback onAdd;
  final ValueChanged<StockHoldingItem> onEdit;
  final ValueChanged<StockHoldingItem> onDelete;

  const DesktopStockHoldingItemScreen({
    super.key,
    required this.hasAnyItems,
    required this.selectedAccountId,
    required this.targetAccounts,
    required this.accountNameMap,
    required this.accountMap,
    required this.stockMap,
    required this.sortedItems,
    required this.onAccountChanged,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount = sortedItems.where((e) => e.isActive).length;

    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '보유주식 관리',
        actions: [
          ElevatedButton.icon(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade600,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.add),
            label: Text(
              '등록',
              style: AppTextStyles.body(
                context,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.indigo.shade100),
              ),
              child: Row(
                children: [
                  Text(
                    '증권계좌 필터',
                    style: AppTextStyles.body(
                      context,
                      color: Colors.indigo.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 260,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.indigo.shade200),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: selectedAccountId,
                          isExpanded: true,
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Colors.indigo.shade700,
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                '전체 증권계좌 보기',
                                style: AppTextStyles.body(
                                  context,
                                  color: Colors.indigo.shade900,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            ...targetAccounts.map((acc) {
                              final nameObj = accountNameMap[acc.accountNameId];
                              final displayName =
                                  nameObj?.accountName ?? '주식계좌';
                              return DropdownMenuItem<String?>(
                                value: acc.id,
                                child: Row(
                                  children: [
                                    if (acc.logoUrl != null &&
                                        acc.logoUrl!.isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: Image.network(
                                          acc.logoUrl!,
                                          width: 22,
                                          height: 22,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        displayName,
                                        style: AppTextStyles.body(
                                          context,
                                          color: Colors.indigo.shade900,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          onChanged: onAccountChanged,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  JText(
                    '표시 ${sortedItems.length}종목 · 보유중 $activeCount개',
                    role: JTextRole.caption,
                    style: AppTextStyles.caption(
                      context,
                      color: Colors.indigo.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child:
                  !hasAnyItems
                      ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: Text(
                            '등록된 보유 주식 내역이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              context,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      )
                      : sortedItems.isEmpty
                      ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: Text(
                            '선택한 증권계좌에 등록된 보유 종목이 없습니다.',
                            style: AppTextStyles.body(
                              context,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: sortedItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = sortedItems[index];

                          final matchedAcc = accountMap[item.accountId];
                          final logoUrl = matchedAcc?.logoUrl;
                          final nameObj =
                              matchedAcc != null
                                  ? accountNameMap[matchedAcc.accountNameId]
                                  : null;
                          final accountName = nameObj?.accountName ?? '주식계좌';

                          final matchedStock = stockMap[item.stockItemId];
                          final stockName =
                              matchedStock?.itemName ?? '알 수 없는 종목';
                          final stockSymbol = matchedStock?.stockCode ?? '';
                          final market = matchedStock?.yahooName ?? '';

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.indigo.shade100),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child:
                                          logoUrl != null && logoUrl.isNotEmpty
                                              ? Image.network(
                                                logoUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (_, __, ___) => Icon(
                                                      Icons.show_chart,
                                                      size: 18,
                                                      color:
                                                          Colors
                                                              .indigo
                                                              .shade600,
                                                    ),
                                              )
                                              : Icon(
                                                Icons.show_chart,
                                                size: 18,
                                                color: Colors.indigo.shade600,
                                              ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    flex: 4,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            if (market.isNotEmpty) ...[
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.indigo.shade50,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  market,
                                                  style: AppTextStyles.caption(
                                                    context,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        Colors.indigo.shade800,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                            ],
                                            Expanded(
                                              child: Text(
                                                stockName,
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
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '$accountName${stockSymbol.isNotEmpty ? ' • $stockSymbol' : ''}${item.initialPurchaseDate != null ? ' • 최초매수: ${item.initialPurchaseDate}' : ''}',
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.grey.shade600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          item.isActive
                                              ? Colors.indigo.shade50
                                              : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color:
                                            item.isActive
                                                ? Colors.indigo.shade200
                                                : Colors.grey.shade300,
                                      ),
                                    ),
                                    child: Text(
                                      item.isActive ? '보유중' : '매도완료',
                                      style: AppTextStyles.caption(
                                        context,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            item.isActive
                                                ? Colors.indigo.shade800
                                                : Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  DesktopEditDeleteButtons(
                                    onEdit: () => onEdit(item),
                                    onDelete: () => onDelete(item),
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
