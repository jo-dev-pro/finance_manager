import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_pension_balance.dart';

class DesktopMonthlyPensionBalanceScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String? selectedAccountValue;
  final List<DesktopMonthAccountSelectorItem> accountFilterItems;
  final List<MonthlyPensionBalance> filteredItems;
  final Map<String, Account> accountMap;
  final Map<String?, AccountName> accountNameMap;
  final Map<String, String> productMap;
  final VoidCallback onAdd;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<String?> onAccountChanged;
  final ValueChanged<MonthlyPensionBalance> onEdit;
  final void Function(MonthlyPensionBalance item, String displayName) onDelete;

  const DesktopMonthlyPensionBalanceScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.selectedAccountValue,
    required this.accountFilterItems,
    required this.filteredItems,
    required this.accountMap,
    required this.accountNameMap,
    required this.productMap,
    required this.onAdd,
    required this.onMonthChanged,
    required this.onAccountChanged,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final totalBalance = filteredItems.fold<double>(
      0,
      (sum, item) => sum + item.balance,
    );

    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '월말연금',
        actions: [
          ElevatedButton.icon(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade600,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.playlist_add),
            label: Text(
              '월말입력',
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
                        months: months,
                        currentMonth: currentMonth,
                        onMonthChanged: onMonthChanged,
                        selectedAccountValue: selectedAccountValue,
                        accountItems: accountFilterItems,
                        onAccountChanged: onAccountChanged,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${filteredItems.length}건 합계',
                          style: AppTextStyles.caption(
                            context,
                            color: Colors.indigo.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.indigo.shade200),
                          ),
                          child: JText(
                            totalBalance.toWon(),
                            role: JTextRole.number,
                            style: AppTextStyles.number(
                              context,
                              color: Colors.indigo.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
                      '$currentMonth에 조건에 해당하는 월말 데이터가 없습니다.',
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
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final balanceItem = filteredItems[index];

                    final matchedAcc = accountMap[balanceItem.accountId];
                    final nameObj =
                        matchedAcc != null
                            ? accountNameMap[matchedAcc.accountNameId]
                            : null;
                    final accountName = nameObj?.accountName ?? '연금계좌';

                    final String displayName =
                        productMap[balanceItem.productId] ?? '알 수 없는 상품';
                    final logoUrl = matchedAcc?.logoUrl;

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
                                                Icons.account_balance,
                                                size: 18,
                                                color: Colors.indigo.shade600,
                                              ),
                                        )
                                        : Icon(
                                          Icons.account_balance,
                                          size: 18,
                                          color: Colors.indigo.shade600,
                                        ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: AppTextStyles.titleMedium(
                                      context,
                                      color: Colors.indigo.shade900,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$accountName · ${balanceItem.yearMonth}',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            JText(
                              balanceItem.balance.toWon(),
                              role: JTextRole.number,
                              style: AppTextStyles.number(
                                context,
                                color: Colors.indigo.shade900,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 16),
                            DesktopEditDeleteButtons(
                              onEdit: () => onEdit(balanceItem),
                              onDelete:
                                  () => onDelete(balanceItem, displayName),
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
