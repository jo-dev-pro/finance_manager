import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_edit_delete_button.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../core/widgets/mobile/mobile_summary_card.dart';
import '../../../../models/investment/investment.dart';

class MobileInvestmentScreen extends StatelessWidget {
  final List<Investment> investments;
  final double totalAmount;
  final VoidCallback onAdd;
  final ValueChanged<Investment> onEdit;
  final ValueChanged<Investment> onDelete;

  const MobileInvestmentScreen({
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
      appBar: MobileAppBar(
        titleText: '투자금 관리',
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
          children: [
            const SizedBox(height: 16),
            MobileSummaryCard(
              title: '총 투자금액',
              mainAmountText: totalAmount.toWon(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child:
                  investments.isEmpty
                      ? Center(
                        child: Text(
                          '등록된 투자 내역이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        itemCount: investments.length,
                        itemBuilder: (context, index) {
                          final item = investments[index];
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
                                    item.description,
                                    style: AppTextStyles.titleMedium(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (item.createdAt != null &&
                                      item.createdAt!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      item.createdAt!,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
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
