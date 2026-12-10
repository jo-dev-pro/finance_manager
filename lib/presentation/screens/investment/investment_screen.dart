import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/edit_delete_button.dart';
import '../../../core/widgets/jtext.dart';
import '../../../core/widgets/main_appbar.dart';
import '../../../core/widgets/main_constrainedbox.dart';
import '../../../core/widgets/summary_card.dart';
import '../../../models/investment/investment.dart';
import '../../../providers/investment/investment_provider.dart';
import 'widgets/investment_dialog.dart';

class InvestmentScreen extends ConsumerWidget {
  const InvestmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final investmentState = ref.watch(investmentProvider);

    return Scaffold(
      appBar: MainAppBar(
        titleText: '투자금 관리',
        actions: [
          context.isMobile
              ? IconButton(
                onPressed: () => _showDialog(context),
                icon: const Icon(Icons.add),
                color: context.primaryColor,
              )
              : ElevatedButton.icon(
                onPressed: () => _showDialog(context),
                icon: const Icon(Icons.add),
                label: Text(
                  '등록',
                  style: AppTextStyles.body(
                    context,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
        ],
      ),
      body: investmentState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Text(
            '데이터를 불러오는 중 오류가 발생했습니다:\n$e',
            style: AppTextStyles.body(context, color: context.errorColor),
          ),
        ),
        data: (investments) {
          final totalAmount = investments.fold<double>(
            0,
            (sum, item) => sum + item.amount,
          );

          return MainConstrainedBox(
            child: Column(
              children: [
                const SizedBox(height: 16),
                SummaryCard(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                              color: Colors.blueAccent,
                                            ),
                                          ),
                                          EditDeleteButtons(
                                            onEdit:
                                                () => _showDialog(
                                                  context,
                                                  investment: item,
                                                ),
                                            onDelete:
                                                () => _confirmDelete(
                                                  context,
                                                  ref,
                                                  item,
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
          );
        },
      ),
    );
  }

  void _showDialog(BuildContext context, {Investment? investment}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => InvestmentDialog(initialData: investment),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Investment investment,
  ) {
    if (investment.id == null) return;

    AppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '\'${investment.description}\' 내역을 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref
              .read(investmentProvider.notifier)
              .deleteInvestment(investment.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '투자 내역이 삭제되었습니다.');
        } catch (e) {
          if (!context.mounted) return;
          AppSnackBar.showError(context, '삭제 실패: $e');
        }
      },
    );
  }
}