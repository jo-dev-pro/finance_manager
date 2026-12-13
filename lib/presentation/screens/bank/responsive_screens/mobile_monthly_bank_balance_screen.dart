import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_edit_delete_button.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_selector_header.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_bank_balance.dart';

class MobileMonthlyBankBalanceScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final List<MonthlyBankBalance> items;
  final Map<String, Account> accountMap;
  final Map<String, AccountName> accountNameMap;
  final VoidCallback onAdd;
  final void Function(MonthlyBankBalance item, String accountName) onEdit;
  final void Function(MonthlyBankBalance item, String accountName) onDelete;

  const MobileMonthlyBankBalanceScreen({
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
    return Scaffold(
      appBar: MobileAppBar(
        titleText: '월말 잔액 관리',
        actions: [
          IconButton(
            onPressed: onAdd,
            icon: const Icon(Icons.playlist_add),
            color: Colors.indigo.shade600,
          ),
        ],
      ),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MobileMonthSelectorHeader(
              months: months,
              currentMonth: currentMonth,
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  items.isEmpty
                      ? Center(
                        child: Text(
                          '$currentMonth에 등록된 월말 은행 데이터가 없습니다.',
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final balanceItem = items[index];

                          final matchedAccount =
                              accountMap[balanceItem.accountId];
                          final nameObj =
                              matchedAccount?.accountNameId != null
                                  ? accountNameMap[matchedAccount!
                                      .accountNameId!]
                                  : null;
                          final accountName = nameObj?.accountName ?? '일반계좌';
                          final String? logoUrl = matchedAccount?.logoUrl;
                          final String? accountNumber =
                              matchedAccount?.accountNumber;

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: Colors.indigo.shade50,
                                    backgroundImage:
                                        logoUrl != null && logoUrl.isNotEmpty
                                            ? NetworkImage(logoUrl)
                                            : null,
                                    child:
                                        (logoUrl == null || logoUrl.isEmpty)
                                            ? Icon(
                                              Icons.account_balance,
                                              size: 16,
                                              color: Colors.indigo.shade600,
                                            )
                                            : null,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                accountName,
                                                style:
                                                    AppTextStyles.titleMedium(
                                                      context,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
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
                                          const SizedBox(height: 4),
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
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      JText(
                                        balanceItem.balance.toWon(),
                                        role: JTextRole.number,
                                        style: AppTextStyles.number(
                                          context,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      MobileEditDeleteButtons(
                                        onEdit:
                                            () => onEdit(
                                              balanceItem,
                                              accountName,
                                            ),
                                        onDelete:
                                            () => onDelete(
                                              balanceItem,
                                              accountName,
                                            ),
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
