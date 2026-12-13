import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_account_card.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_month_selector_header.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/desktop/desktop_summary_card.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../providers/bank/bank_provider.dart';

class DesktopBankScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final String lastYearMonth;
  final List<BankAccountItem> rawItems;
  final VoidCallback onOpenMonthlyBank;

  const DesktopBankScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.lastYearMonth,
    required this.rawItems,
    required this.onOpenMonthlyBank,
  });

  @override
  Widget build(BuildContext context) {
    final items =
        rawItems.where((item) {
          return item.account.accountType.toUpperCase() == '은행';
        }).toList();

    final double totalCurrentBalance = items.fold(
      0,
      (sum, i) => sum + i.currentBalance,
    );
    final double totalDiffFromLastMonth = items.fold(
      0,
      (sum, i) => sum + i.diffFromLastMonth,
    );

    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '은행 자산 현황',
        actions: [
          ElevatedButton.icon(
            onPressed: onOpenMonthlyBank,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade600,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              '월말은행',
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
                    Flexible(
                      child: DesktopMonthSelectorHeader(
                        months: months,
                        currentMonth: currentMonth,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '전월 비교: $lastYearMonth',
                          style: AppTextStyles.caption(
                            context,
                            color: Colors.indigo.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.indigo.shade200),
                          ),
                          child: Text(
                            '총 ${items.length}건',
                            style: AppTextStyles.caption(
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
              DesktopSummaryCard(
                title: '은행 자산',
                mainAmountText: totalCurrentBalance.toWon(),
                diffFromLastMonth: totalDiffFromLastMonth,
              ),
              const SizedBox(height: 14),
              const DesktopSectionTitle('계좌 목록'),
              if (items.isEmpty)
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
                      '등록된 은행 계좌/자산 내역이 없습니다.',
                      style: AppTextStyles.body(context, color: Colors.grey),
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
                    final item = items[index];
                    final account = item.account;
                    return DesktopAccountCard(
                      logoUrl: account.logoUrl,
                      institution: account.accountNumber ?? '',
                      accountName: item.productName,
                      totalBalance: item.currentBalance,
                      diffFromLastMonth: item.diffFromLastMonth,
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
