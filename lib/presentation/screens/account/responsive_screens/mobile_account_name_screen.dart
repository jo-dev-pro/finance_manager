import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_app_dialog.dart';
import '../../../../core/widgets/mobile/mobile_edit_delete_button.dart';
import '../../../../core/widgets/mobile/mobile_main_appbar.dart';
import '../../../../models/account/account_name.dart';
import '../../../../providers/account/account_name_provider.dart';

class MobileAccountNameScreen extends ConsumerWidget {
  final List<AccountName> accountNames;
  final VoidCallback onAdd;
  final ValueChanged<AccountName> onEdit;

  const MobileAccountNameScreen({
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

    MobileAppDialog.showDeleteConfirm(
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
      appBar: MobileMainAppBar(
        titleText: '계좌명 관리',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Expanded(
              child:
                  accountNames.isEmpty
                      ? Center(
                        child: Text(
                          '등록된 계좌명이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : ListView.builder(
                        itemCount: accountNames.length,
                        itemBuilder: (context, index) {
                          final accountName = accountNames[index];

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.label_outline,
                                      size: 20,
                                      color: Colors.indigo.shade700,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: JText(
                                      accountName.accountName,
                                      role: JTextRole.titleMedium,
                                      style: AppTextStyles.titleMedium(
                                        context,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  MobileEditDeleteButtons(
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