import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_account_selector_header.dart';
import '../terminated_pension_product_screen.dart';

class MobileTerminatedPensionProductsScreen extends StatelessWidget {
  final String? selectedAccountValue;
  final List<MobileMonthAccountSelectorItem> accountFilterItems;
  final List<TerminatedPensionRowData> rows;
  final ValueChanged<String?> onAccountChanged;

  const MobileTerminatedPensionProductsScreen({
    super.key,
    required this.selectedAccountValue,
    required this.accountFilterItems,
    required this.rows,
    required this.onAccountChanged,
  });

  double _resolveProductNameFontSize(String name) {
    final length = name.trim().length;
    if (length >= 36) return 13.0;
    if (length >= 24) return 14.0;
    return 15.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(titleText: '해지 연금 상품 내역'),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3.0),
              child: MobileMonthAccountSelectorHeader(
                months: const [],
                currentMonth: '',
                onMonthChanged: (_) {},
                selectedAccountValue: selectedAccountValue,
                accountItems: accountFilterItems,
                onAccountChanged: onAccountChanged,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child:
                  rows.isEmpty
                      ? Center(
                        child: Text(
                          '해지된 연금 상품이 없습니다.',
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : ListView.separated(
                        itemCount: rows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          final productFontSize = _resolveProductNameFontSize(
                            row.productName,
                          );
                          final logoUrl = row.logoUrl;

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    row.productName,
                                    style: AppTextStyles.titleMedium(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ).copyWith(
                                      fontSize: productFontSize,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            if (logoUrl != null &&
                                                logoUrl.isNotEmpty) ...[
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                child: Image.network(
                                                  logoUrl,
                                                  width: 18,
                                                  height: 18,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        _,
                                                        __,
                                                        ___,
                                                      ) => const Icon(
                                                        Icons.account_balance,
                                                        size: 16,
                                                        color: Colors.grey,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                            ] else ...[
                                              const Icon(
                                                Icons.account_balance,
                                                size: 16,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 6),
                                            ],
                                            Expanded(
                                              child: Text(
                                                row.accountName,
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
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.indigo.shade50,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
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
                                    ],
                                  ),
                                  const Divider(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      JText(
                                        '원금: ${row.principal.toWon()}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(context),
                                      ),
                                      JText(
                                        '매도액: ${row.totalSale.toWon()}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(context),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '손익',
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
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
                                          const SizedBox(width: 4),
                                          JText(
                                            ' (${row.returnRate.toSignedPercent()})',
                                            role: JTextRole.caption,
                                            signedValue: row.returnRate,
                                            style: AppTextStyles.caption(
                                              context,
                                              fontWeight: FontWeight.bold,
                                            ),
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
            ),
          ],
        ),
      ),
    );
  }
}
