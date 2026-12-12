import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../../core/widgets/desktop/desktop_edit_delete_button.dart';
import '../../../../core/widgets/desktop/desktop_main_appbar.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account_name.dart';
import '../../../../providers/account/account_name_provider.dart';

class DesktopAccountNameScreen extends ConsumerWidget {
  final List<AccountName> accountNames;
  final VoidCallback onAdd;
  final ValueChanged<AccountName> onEdit;

  const DesktopAccountNameScreen({
    super.key,
    required this.accountNames,
    required this.onAdd,
    required this.onEdit,
  });

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AccountName accountName,
  ) {
    if (accountName.id == null) return;

    DesktopAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '\'${accountName.accountName}\' 계좌명을 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref
              .read(accountNameProvider.notifier)
              .deleteAccountName(accountName.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '계좌명이 삭제되었습니다.');
        } catch (e) {
          if (!context.mounted) return;
          AppSnackBar.showError(context, '삭제 실패: $e');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: DesktopMainAppBar(
        titleText: '계좌명 관리',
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
                    '등록된 계좌명 목록',
                    style: AppTextStyles.titleMedium(
                      context,
                      color: Colors.indigo.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  JText(
                    '총 ${accountNames.length}개',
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
            Expanded(
              child:
                  accountNames.isEmpty
                      ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: Text(
                            '등록된 계좌명이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              context,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      )
                      : ListView.separated(
                        itemCount: accountNames.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final accountName = accountNames[index];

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
                                      Icons.label_outline,
                                      size: 20,
                                      color: Colors.indigo.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: JText(
                                      accountName.accountName,
                                      role: JTextRole.titleMedium,
                                      style: AppTextStyles.titleMedium(
                                        context,
                                        color: Colors.indigo.shade900,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  DesktopEditDeleteButtons(
                                    onEdit: () => onEdit(accountName),
                                    onDelete:
                                        () => _confirmDelete(
                                          context,
                                          ref,
                                          accountName,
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