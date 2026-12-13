import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../providers/account/account_provider.dart';

class DesktopAccountScreen extends ConsumerWidget {
  final List<Account> accounts;
  final Map<String?, AccountName> accountNameMap;
  final VoidCallback onAdd;
  final ValueChanged<Account> onEdit;

  const DesktopAccountScreen({
    super.key,
    required this.accounts,
    required this.accountNameMap,
    required this.onAdd,
    required this.onEdit,
  });

  void _confirmDelete(BuildContext context, WidgetRef ref, Account account) {
    if (account.id == null) return;

    DesktopAppDialog.showDeleteConfirm(
      context,
      title: '계좌 삭제',
      content: '"${account.financialInstitution} 계좌"를 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref.read(accountProvider.notifier).deleteAccount(account.id!);
          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '계좌가 삭제되었습니다.');
        } catch (e) {
          if (!context.mounted) return;
          AppSnackBar.showError(context, '삭제 실패: $e');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeCount = accounts.where((a) => a.status == '활동').length;

    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '계좌 관리',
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
                    Text(
                      '등록된 계좌 현황',
                      style: AppTextStyles.titleMedium(
                        context,
                        color: Colors.indigo.shade900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    JText(
                      '전체 ${accounts.length}개 · 활동 $activeCount개',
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
              const SizedBox(height: 14),
              if (accounts.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.indigo.shade100),
                  ),
                  child: Text(
                    '등록된 계좌 내역이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(
                      context,
                      color: Colors.grey.shade600,
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: accounts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    final accountNameObj =
                        accountNameMap[account.accountNameId];
                    final accountName = accountNameObj?.accountName ?? '지정 안됨';
                    final status = account.status;
                    final logoUrl = account.logoUrl;
                    final isForeign = account.isForeignCurrency;
                    final currencyLabel = isForeign ? 'USD' : 'KRW';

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
                                    (logoUrl != null && logoUrl.isNotEmpty)
                                        ? Image.network(
                                          logoUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (_, __, ___) => Icon(
                                                Icons.account_balance,
                                                color: Colors.indigo.shade600,
                                                size: 18,
                                              ),
                                        )
                                        : Icon(
                                          Icons.account_balance,
                                          color: Colors.indigo.shade600,
                                          size: 18,
                                        ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    accountName,
                                    style: AppTextStyles.titleMedium(
                                      context,
                                      color: Colors.indigo.shade900,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${account.financialInstitution} · ${account.accountType}',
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
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    isForeign
                                        ? Colors.orange.shade50
                                        : Colors.indigo.shade50,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color:
                                      isForeign
                                          ? Colors.orange.shade200
                                          : Colors.indigo.shade200,
                                ),
                              ),
                              child: Text(
                                currencyLabel,
                                style: AppTextStyles.caption(
                                  context,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isForeign
                                          ? Colors.orange.shade800
                                          : Colors.indigo.shade700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 72,
                              child: Text(
                                '상태: $status',
                                textAlign: TextAlign.right,
                                style: AppTextStyles.caption(
                                  context,
                                  color:
                                      status == '활동'
                                          ? Colors.green.shade700
                                          : Colors.red.shade400,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            DesktopEditDeleteButtons(
                              onEdit: () => onEdit(account),
                              onDelete:
                                  () => _confirmDelete(context, ref, account),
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
