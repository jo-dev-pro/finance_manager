import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/edit_delete_button.dart';
import '../../../core/widgets/main_appbar.dart';
import '../../../core/widgets/main_constrainedbox.dart';
import '../../../models/account/account.dart';
import '../../../providers/account/account_name_provider.dart';
import '../../../providers/account/account_provider.dart';
import 'widgets/account_dialog.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);

    return Scaffold(
      appBar: MainAppBar(
        titleText: '계좌 관리',
        actions: [
          context.isMobile
              ? IconButton(
                onPressed: () => _showDialog(context, ref, null),
                icon: const Icon(Icons.add),
                color: context.primaryColor,
              )
              : ElevatedButton.icon(
                onPressed: () => _showDialog(context, ref, null),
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
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text(
            '계좌를 불러오지 못했습니다: $err',
            style: AppTextStyles.body(context, color: context.errorColor),
          ),
        ),
        data: (accounts) {
          return accountNamesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(
              child: Text(
                '계좌 명칭을 불러오지 못했습니다: $err',
                style: AppTextStyles.body(context, color: context.errorColor),
              ),
            ),
            data: (accountNames) {
              final accountNameMap = {for (var an in accountNames) an.id: an};

              return MainConstrainedBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Expanded(
                      child:
                          accounts.isEmpty
                              ? Center(
                                child: Text(
                                  '등록된 계좌 내역이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.body(
                                    context,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                              : ListView.builder(
                                itemCount: accounts.length,
                                itemBuilder: (context, index) {
                                  final account = accounts[index];
                                  final accountNameObj =
                                      accountNameMap[account.accountNameId];
                                  final accountName =
                                      accountNameObj?.accountName ?? '지정 안됨';
                                  final status = account.status;
                                  final logoUrl = account.logoUrl;

                                  final isForeign = account.isForeignCurrency;
                                  final currencyLabel =
                                      isForeign ? 'USD' : 'KRW';

                                  return Card(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                      leading: SizedBox(
                                        height: 30,
                                        width: 30,
                                        child: CircleAvatar(
                                          backgroundColor:
                                              Colors.indigo.shade50,
                                          backgroundImage:
                                              (logoUrl != null &&
                                                      logoUrl.isNotEmpty)
                                                  ? NetworkImage(logoUrl)
                                                  : null,
                                          child:
                                              (logoUrl == null ||
                                                      logoUrl.isEmpty)
                                                  ? const Icon(
                                                    Icons.account_balance,
                                                    color: Colors.indigo,
                                                    size: 15,
                                                  )
                                                  : null,
                                        ),
                                      ),
                                      title: Text(
                                        accountName,
                                        style: AppTextStyles.titleMedium(
                                          context,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Row(
                                          children: [
                                            Flexible(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        isForeign
                                                            ? Colors
                                                                .orange
                                                                .shade50
                                                            : Colors
                                                                .blue
                                                                .shade50,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          isForeign
                                                              ? Colors
                                                                  .orange
                                                                  .shade200
                                                              : Colors
                                                                  .blue
                                                                  .shade200,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    currencyLabel,
                                                    style: AppTextStyles.caption(
                                                      context,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          isForeign
                                                              ? Colors
                                                                  .orange
                                                                  .shade800
                                                              : Colors
                                                                  .blue
                                                                  .shade800,
                                                    ).copyWith(fontSize: 11),
                                                    maxLines: 1,
                                                    softWrap: false,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              '상태: $status',
                                              style: AppTextStyles.caption(
                                                context,
                                                color:
                                                    status == '활동'
                                                        ? Colors.green.shade700
                                                        : Colors.red.shade400,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              maxLines: 1,
                                              softWrap: false,
                                            ),
                                          ],
                                        ),
                                      ),
                                      trailing: EditDeleteButtons(
                                        onEdit:
                                            () => _showDialog(
                                              context,
                                              ref,
                                              account,
                                            ),
                                        onDelete:
                                            () => _confirmDelete(
                                              context,
                                              ref,
                                              account,
                                            ),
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
          );
        },
      ),
    );
  }

  void _showDialog(
    BuildContext context,
    WidgetRef ref,
    Account? account,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AccountDialog(initialAccount: account),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Account account) {
    if (account.id == null) return;

    AppDialog.showDeleteConfirm(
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
}