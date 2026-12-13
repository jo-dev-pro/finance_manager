import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../terminated_pension_product_screen.dart';

class DesktopTerminatedPensionProductsScreen extends StatelessWidget {
  final String? selectedAccountValue;
  final List<DesktopMonthAccountSelectorItem> accountFilterItems;
  final List<TerminatedPensionRowData> rows;
  final ValueChanged<String?> onAccountChanged;

  const DesktopTerminatedPensionProductsScreen({
    super.key,
    required this.selectedAccountValue,
    required this.accountFilterItems,
    required this.rows,
    required this.onAccountChanged,
  });

  @override
  Widget build(BuildContext context) {
    final totalProfit = rows.fold<double>(0.0, (sum, r) => sum + r.profit);

    return Scaffold(
      appBar: const DesktopAppBar(titleText: '해지 연금 상품 내역'),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: DesktopMonthAccountSelectorHeader(
                      months: const [],
                      currentMonth: '',
                      onMonthChanged: (_) {},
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
                        '해지 ${rows.length}건 · 누적 손익 ',
                        style: AppTextStyles.caption(
                          context,
                          color: Colors.indigo.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      JText(
                        totalProfit.toSignedWon(),
                        role: JTextRole.number,
                        signedValue: totalProfit,
                        style: AppTextStyles.number(
                          context,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child:
                  rows.isEmpty
                      ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: Text(
                            '해지된 연금 상품이 없습니다.',
                            style: AppTextStyles.body(
                              context,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: rows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          final logoUrl = row.logoUrl;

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
                                                      color:
                                                          Colors
                                                              .indigo
                                                              .shade600,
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
                                    flex: 4,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          row.productName,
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
                                          row.accountName,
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
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '해지 ${row.closedMonth}',
                                      style: AppTextStyles.caption(
                                        context,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.indigo.shade700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      JText(
                                        '원금 ${row.principal.toWon()}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      JText(
                                        '매도 ${row.totalSale.toWon()}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 20),
                                  SizedBox(
                                    width: 135,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        JText(
                                          row.profit.toSignedWon(),
                                          role: JTextRole.number,
                                          signedValue: row.profit,
                                          style: AppTextStyles.number(
                                            context,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        JText(
                                          row.returnRate.toSignedPercent(),
                                          role: JTextRole.caption,
                                          signedValue: row.returnRate,
                                          style: AppTextStyles.caption(
                                            context,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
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
