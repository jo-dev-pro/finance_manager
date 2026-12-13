import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_summary_card.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/investment/investment.dart';

class DesktopInvestmentScreen extends StatelessWidget {
  final List<Investment> investments;
  final double totalAmount;
  final VoidCallback onAdd;
  final ValueChanged<Investment> onEdit;
  final ValueChanged<Investment> onDelete;

  const DesktopInvestmentScreen({
    super.key,
    required this.investments,
    required this.totalAmount,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '투자금 관리',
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
            DesktopSummaryCard(
              title: '총 투자금액',
              mainAmountText: totalAmount.toWon(),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.indigo.shade100),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '투자금 내역',
                    style: AppTextStyles.titleMedium(
                      context,
                      color: Colors.indigo.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  JText(
                    '총 ${investments.length}건',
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
            const SizedBox(height: 12),
            Expanded(
              child:
                  investments.isEmpty
                      ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: Text(
                            '등록된 투자 내역이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              context,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: investments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = investments[index];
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
                                    child: Icon(
                                      Icons.payments_outlined,
                                      size: 20,
                                      color: Colors.indigo.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.description,
                                          style: AppTextStyles.titleMedium(
                                            context,
                                            color: Colors.indigo.shade900,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (item.createdAt != null &&
                                            item.createdAt!.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            item.createdAt!,
                                            style: AppTextStyles.caption(
                                              context,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  JText(
                                    item.amount.toWon(),
                                    role: JTextRole.number,
                                    emphasized: true,
                                    style: AppTextStyles.number(
                                      context,
                                      emphasized: true,
                                      color: Colors.indigo.shade600,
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
