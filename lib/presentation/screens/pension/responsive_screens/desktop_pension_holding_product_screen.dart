import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_main_appbar.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/pension/pension_holding_product.dart';

class DesktopPensionHoldingProductScreen extends StatelessWidget {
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

  const DesktopPensionHoldingProductScreen({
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
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          logoUrl,
          width: 24,
          height: 24,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            Icons.account_balance,
            size: 16,
            color: Colors.indigo.shade600,
          ),
        ),
      );
    }
    return Icon(
      Icons.account_balance,
      size: 16,
      color: Colors.indigo.shade600,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = sortedAccountProducts.where((e) => e.isActive).length;

    return Scaffold(
      appBar: DesktopMainAppBar(
        titleText: '보유상품 관리',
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
                    '연금계좌 필터',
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
                                '전체 연금계좌 보기',
                                style: AppTextStyles.body(
                                  context,
                                  color: Colors.indigo.shade900,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            ...pensionAccounts.map((acc) {
                              final nameObj = accountNameMap[acc.accountNameId];
                              final displayName =
                                  nameObj?.accountName ?? '연금계좌';
                              return DropdownMenuItem<String?>(
                                value: acc.id,
                                child: Row(
                                  children: [
                                    _buildAccountLogo(acc.logoUrl),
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
                    '표시 ${sortedAccountProducts.length}개 · 활동 $activeCount개',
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
              child: !hasAnyProducts
                  ? Center(
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.indigo.shade100),
                        ),
                        child: Text(
                          '등록된 계좌별 연금상품이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    )
                  : sortedAccountProducts.isEmpty
                      ? Center(
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.indigo.shade100),
                            ),
                            child: Text(
                              '선택한 연금계좌에 등록된 보유 상품이 없습니다.',
                              style: AppTextStyles.body(
                                context,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: sortedAccountProducts.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = sortedAccountProducts[index];

                            final matchedAcc = accountMap[item.accountId];
                            final logoUrl = matchedAcc?.logoUrl;
                            final nameObj = matchedAcc != null
                                ? accountNameMap[matchedAcc.accountNameId]
                                : null;
                            final accountName = nameObj?.accountName ?? '연금계좌';
                            final productName =
                                productMap[item.productId] ?? '알 수 없는 상품';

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
                                      child: Center(
                                        child: _buildAccountLogo(logoUrl),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      flex: 4,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            productName,
                                            style: AppTextStyles.titleMedium(
                                              context,
                                              color: Colors.indigo.shade900,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 3),
                                          Row(
                                            children: [
                                              Text(
                                                accountName,
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.grey.shade700,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                '최초 매수일: ${item.initialPurchaseDate ?? '미입력'}',
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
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
                                        color: item.isActive
                                            ? Colors.indigo.shade50
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: item.isActive
                                              ? Colors.indigo.shade200
                                              : Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Text(
                                        item.isActive ? '활동중' : '비활동',
                                        style: AppTextStyles.caption(
                                          context,
                                          fontWeight: FontWeight.bold,
                                          color: item.isActive
                                              ? Colors.indigo.shade800
                                              : Colors.grey.shade600,
                                        ).copyWith(fontSize: 11),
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