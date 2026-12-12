import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../models/account/account_name.dart';
import '../../../providers/account/account_name_provider.dart';
import 'responsive_screens/desktop_account_name_screen.dart';
import 'responsive_screens/mobile_account_name_screen.dart';
import 'widgets/account_name_dialog.dart';

class AccountNameScreen extends ConsumerWidget {
  const AccountNameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountNameAsync = ref.watch(accountNameProvider);

    return accountNameAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text(
            '오류가 발생했습니다: $err',
            style: AppTextStyles.body(context, color: context.errorColor),
          ),
        ),
      ),
      data: (accountNames) {
        if (context.isMobile) {
          return MobileAccountNameScreen(
            accountNames: accountNames,
            onAdd: () => openAccountNameForm(context, null),
            onEdit: (item) => openAccountNameForm(context, item),
          );
        }

        return DesktopAccountNameScreen(
          accountNames: accountNames,
          onAdd: () => openAccountNameForm(context, null),
          onEdit: (item) => openAccountNameForm(context, item),
        );
      },
    );
  }
}

void openAccountNameForm(BuildContext context, AccountName? accountName) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AccountNameDialog(accountName: accountName),
    );
    return;
  }

  showDialog(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.indigo.shade100),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: AccountNameDialog(accountName: accountName),
      ),
    ),
  );
}