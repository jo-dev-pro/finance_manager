import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_selector_header.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_bank_balance.dart';

class DesktopMonthlyBankBalanceScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final List<MonthlyBankBalance> items;
  final Map<String, Account> accountMap;
  final Map<String, AccountName> accountNameMap;
  final VoidCallback onAdd;
  final void Function(MonthlyBankBalance item, String accountName) onEdit;
  final void Function(MonthlyBankBalance item, String accountName) onDelete;

  const DesktopMonthlyBankBalanceScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.items,
    required this.accountMap,
    required this.accountNameMap,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final totalBalance = items.fold<double>(
      0,
      (sum, item) => sum + item.balance,
    );

    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '월말 잔액 관리',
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: DesktopMonthSelectorHeader(
                        months: months,
                        currentMonth: currentMonth,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${items.length}개 계좌 합계',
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
              if (items.isEmpty)
                Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.indigo.shade100),
                    ),
                    child: Center(
                      child: Text(
                        '$currentMonth에 등록된 월말 은행 데이터가 없습니다.',
                        style: AppTextStyles.body(
                          context,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final balanceItem = items[index];

                    final matchedAccount = accountMap[balanceItem.accountId];
                    final nameObj =
                        matchedAccount?.accountNameId != null
                            ? accountNameMap[matchedAccount!.accountNameId!]
                            : null;
                    final accountName = nameObj?.accountName ?? '일반계좌';
                    final String? logoUrl = matchedAccount?.logoUrl;
                    final String? accountNumber = matchedAccount?.accountNumber;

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
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          accountName,
                                          style: AppTextStyles.titleMedium(
                                            context,
                                            color: Colors.indigo.shade900,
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
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.indigo.shade50,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          balanceItem.yearMonth,
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.indigo.shade700,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          softWrap: false,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (accountNumber != null &&
                                      accountNumber.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    JText(
                                      accountNumber,
                                      role: JTextRole.caption,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.grey.shade600,
                                      ),
                                      maxLines: 1,
                                      overflow: true,
                                    ),
                                  ],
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
                              onEdit: () => onEdit(balanceItem, accountName),
                              onDelete:
                                  () => onDelete(balanceItem, accountName),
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
