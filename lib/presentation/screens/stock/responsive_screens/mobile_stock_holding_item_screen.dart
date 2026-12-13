import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_edit_delete_button.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/stock/stock_holding_item.dart';
import '../../../../models/stock/stock_item.dart';

class MobileStockHoldingItemScreen extends StatelessWidget {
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

  const MobileStockHoldingItemScreen({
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
    return Scaffold(
      appBar: MobileAppBar(
        titleText: '보유주식 관리',
        actions: [
          IconButton(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            color: Colors.indigo.shade600,
          ),
        ],
      ),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: context.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    '증권계좌 필터: ',
                    style: AppTextStyles.body(
                      context,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: selectedAccountId,
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(
                              '계좌 보기',
                              style: AppTextStyles.body(
                                context,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ...targetAccounts.map((acc) {
                            final nameObj = accountNameMap[acc.accountNameId];
                            final displayName = nameObj?.accountName ?? '주식계좌';
                            return DropdownMenuItem<String?>(
                              value: acc.id,
                              child: Row(
                                children: [
                                  if (acc.logoUrl != null &&
                                      acc.logoUrl!.isNotEmpty)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.network(
                                        acc.logoUrl!,
                                        width: 25,
                                        height: 25,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  const SizedBox(width: 4),
                                  Text(
                                    displayName,
                                    style: AppTextStyles.body(context),
                                    overflow: TextOverflow.ellipsis,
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
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  !hasAnyItems
                      ? Center(
                        child: Text(
                          '등록된 보유 주식 내역이 없습니다.\n우측 상단의 + 버튼을 눌러 추가해 보세요.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.titleMedium(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : sortedItems.isEmpty
                      ? Center(
                        child: Text(
                          '선택한 증권계좌에 등록된 보유 종목이 없습니다.',
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : ListView.builder(
                        itemCount: sortedItems.length,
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

                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (market.isNotEmpty) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            market,
                                            style: AppTextStyles.caption(
                                              context,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blue.shade800,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Expanded(
                                        child: Text(
                                          stockName,
                                          style: AppTextStyles.titleMedium(
                                            context,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              if (logoUrl != null &&
                                                  logoUrl.isNotEmpty)
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  child: Image.network(
                                                    logoUrl,
                                                    width: 25,
                                                    height: 25,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              const SizedBox(width: 4),
                                              Text(
                                                accountName,
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.grey.shade600,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                stockSymbol.isNotEmpty
                                                    ? ' • $stockSymbol'
                                                    : '',
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.grey.shade600,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      item.isActive
                                                          ? Colors.green.shade50
                                                          : Colors
                                                              .grey
                                                              .shade100,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  border: Border.all(
                                                    color:
                                                        item.isActive
                                                            ? Colors
                                                                .green
                                                                .shade200
                                                            : Colors
                                                                .grey
                                                                .shade300,
                                                  ),
                                                ),
                                                child: Text(
                                                  item.isActive
                                                      ? '보유중'
                                                      : '매도완료',
                                                  style: AppTextStyles.caption(
                                                    context,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        item.isActive
                                                            ? Colors
                                                                .green
                                                                .shade700
                                                            : Colors
                                                                .grey
                                                                .shade600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.initialPurchaseDate != null
                                                ? ' • 최초매수: ${item.initialPurchaseDate}'
                                                : '',
                                            style: AppTextStyles.caption(
                                              context,
                                              color: Colors.grey.shade600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                      MobileEditDeleteButtons(
                                        onEdit: () => onEdit(item),
                                        onDelete: () => onDelete(item),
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
