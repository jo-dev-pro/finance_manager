import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_account_card.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_month_selector_header.dart';
import '../../../../core/widgets/mobile/mobile_section_title.dart';
import '../../../../core/widgets/mobile/mobile_summary_card.dart';
import '../../../../providers/bank/bank_provider.dart';

class MobileBankScreen extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final List<BankAccountItem> rawItems;
  final VoidCallback onOpenMonthlyBank;

  const MobileBankScreen({
    super.key,
    required this.months,
    required this.currentMonth,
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
      appBar: MobileAppBar(
        titleText: '은행 자산 현황',
        actions: [
          IconButton(
            onPressed: onOpenMonthlyBank,
            icon: const Icon(Icons.calendar_month_outlined),
            color: Colors.indigo.shade600,
          ),
        ],
      ),
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MobileMonthSelectorHeader(
                months: months,
                currentMonth: currentMonth,
              ),
              const SizedBox(height: 16),
              MobileSummaryCard(
                title: '은행 자산',
                mainAmountText: totalCurrentBalance.toWon(),
                diffFromLastMonth: totalDiffFromLastMonth,
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('계좌 목록'),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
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
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final account = item.account;
                    return MobileAccountCard(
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
