import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_edit_delete_button.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/pension/pension_holding_product.dart';

class MobilePensionHoldingProductScreen extends StatelessWidget {
  final bool hasAnyProducts;
  final String? selectedAccountId;
  final List<Account> pensionAccounts;
  final Map<String?, AccountName> accountNameMap;
  final Map<String, Account> accountMap;
  final Map<String, String> productMap;
  final List<PensionHoldingProduct> sortedAccountProducts;
  final VoidCallback onAdd;
  final ValueChanged<String?> onAccountChanged;
  final ValueChanged<PensionHoldingProduct> onEdit;
  final ValueChanged<PensionHoldingProduct> onDelete;

  const MobilePensionHoldingProductScreen({
    super.key,
    required this.hasAnyProducts,
    required this.selectedAccountId,
    required this.pensionAccounts,
    required this.accountNameMap,
    required this.accountMap,
    required this.productMap,
    required this.sortedAccountProducts,
    required this.onAdd,
    required this.onAccountChanged,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _buildAccountLogo(String? logoUrl) {
    if (logoUrl != null && logoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          logoUrl,
          width: 24,
          height: 24,
          fit: BoxFit.cover,
          errorBuilder:
              (_, __, ___) => const Icon(
                Icons.account_balance,
                size: 16,
                color: Colors.grey,
              ),
        ),
      );
    }
    return const Icon(Icons.account_balance, size: 16, color: Colors.indigo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(
        titleText: '보유상품 관리',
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
                    '연금계좌 필터: ',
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
                          ...pensionAccounts.map((acc) {
                            final nameObj = accountNameMap[acc.accountNameId];
                            final displayName = nameObj?.accountName ?? '연금계좌';
                            return DropdownMenuItem<String?>(
                              value: acc.id,
                              child: Row(
                                children: [
                                  _buildAccountLogo(acc.logoUrl),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      displayName,
                                      style: AppTextStyles.body(context),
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
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  !hasAnyProducts
                      ? Center(
                        child: Text(
                          '등록된 계좌별 연금상품이 없습니다.\n상단의 + 버튼을 눌러 추가해 보세요.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : sortedAccountProducts.isEmpty
                      ? Center(
                        child: Text(
                          '선택한 연금계좌에 등록된 보유 상품이 없습니다.',
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : ListView.builder(
                        itemCount: sortedAccountProducts.length,
                        itemBuilder: (context, index) {
                          final item = sortedAccountProducts[index];

                          final matchedAcc = accountMap[item.accountId];
                          final logoUrl = matchedAcc?.logoUrl;
                          final nameObj =
                              matchedAcc != null
                                  ? accountNameMap[matchedAcc.accountNameId]
                                  : null;
                          final accountName = nameObj?.accountName ?? '연금계좌';

                          final productName =
                              productMap[item.productId] ?? '알 수 없는 상품';

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    productName,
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
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                _buildAccountLogo(logoUrl),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    accountName,
                                                    style:
                                                        AppTextStyles.caption(
                                                          context,
                                                          color:
                                                              Colors
                                                                  .grey
                                                                  .shade600,
                                                        ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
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
                                                            ? Colors
                                                                .green
                                                                .shade50
                                                            : Colors
                                                                .grey
                                                                .shade100,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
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
                                                        ? '활동중'
                                                        : '비활동',
                                                    style:
                                                        AppTextStyles.caption(
                                                          context,
                                                          fontWeight:
                                                              FontWeight.bold,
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
                                            const SizedBox(height: 6),
                                            Text(
                                              '최초 매수일: ${item.initialPurchaseDate ?? '미입력'}',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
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
