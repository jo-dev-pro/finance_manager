import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../models/account/account.dart';
import '../../../providers/account/account_name_provider.dart';
import '../../../providers/account/account_provider.dart';
import 'responsive_screens/desktop_account_screen.dart';
import 'responsive_screens/mobile_account_screen.dart';
import 'widgets/account_dialog.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);

    return accountsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text(
            '계좌를 불러오지 못했습니다: $err',
            style: AppTextStyles.body(context, color: context.errorColor),
          ),
        ),
      ),
      data: (accounts) {
        return accountNamesAsync.when(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => Scaffold(
            body: Center(
              child: Text(
                '계좌 명칭을 불러오지 못했습니다: $err',
                style: AppTextStyles.body(context, color: context.errorColor),
              ),
            ),
          ),
          data: (accountNames) {
            final accountNameMap = {for (var an in accountNames) an.id: an};

            if (context.isMobile) {
              return MobileAccountScreen(
                accounts: accounts,
                accountNameMap: accountNameMap,
                onAdd: () => openAccountForm(context, null),
                onEdit: (acc) => openAccountForm(context, acc),
              );
            }

            return DesktopAccountScreen(
              accounts: accounts,
              accountNameMap: accountNameMap,
              onAdd: () => openAccountForm(context, null),
              onEdit: (acc) => openAccountForm(context, acc),
            );
          },
        );
      },
    );
  }
}

void openAccountForm(BuildContext context, Account? account) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AccountDialog(initialAccount: account),
    );
    return;
  }

  showDialog(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.indigo.shade100),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: AccountDialog(initialAccount: account),
      ),
    ),
  );
}