import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_bank_balance.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_bank_balance_provider.dart';
import '../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../core/widgets/mobile/mobile_app_dialog.dart';
import 'responsive_screens/desktop_monthly_bank_balance_screen.dart';
import 'responsive_screens/mobile_monthly_bank_balance_screen.dart';
import 'widgets/monthly_bank_balance_dialog.dart';

class MonthlyBankBalanceScreen extends ConsumerWidget {
  final String? initialYearMonth;

  const MonthlyBankBalanceScreen({super.key, this.initialYearMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableMonthsAsync = ref.watch(availableYearMonthsProvider);
    final selectedMonth = ref.watch(selectedYearMonthProvider);

    final targetMonth =
        selectedMonth ??
        initialYearMonth ??
        DateFormat('yyyy-MM').format(DateTime.now());

    return availableMonthsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text(
            '기준월 정보를 불러올 수 없습니다: $err',
            style: AppTextStyles.body(context, color: context.errorColor),
          ),
        ),
      ),
      data: (months) {
        if (months.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text(
                '등록된 월말 잔액 데이터가 없습니다.',
                style: AppTextStyles.body(context, color: Colors.grey),
              ),
            ),
          );
        }

        final activeCurrentMonth =
            (months.contains(targetMonth)) ? targetMonth : months.first;

        if (selectedMonth == null || !months.contains(selectedMonth)) {
          Future.microtask(() {
            ref
                .read(selectedYearMonthProvider.notifier)
                .select(activeCurrentMonth);
          });
        }

        final balancesAsync = ref.watch(
          monthlyBankBalanceProvider(activeCurrentMonth),
        );
        final accountsAsync = ref.watch(accountProvider);
        final accountNamesAsync = ref.watch(accountNameProvider);

        return balancesAsync.when(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => Scaffold(
            body: Center(
              child: Text(
                '데이터를 불러오지 못했습니다: $err',
                style: AppTextStyles.body(context, color: context.errorColor),
              ),
            ),
          ),
          data: (items) {
            final accounts = accountsAsync.value ?? [];
            final accountNames = accountNamesAsync.value ?? [];

            final accountMap = {for (var a in accounts) a.id!: a};
            final accountNameMap = <String, AccountName>{
              for (var an in accountNames)
                if (an.id != null) an.id!: an,
            };

            if (context.isMobile) {
              return MobileMonthlyBankBalanceScreen(
                months: months,
                currentMonth: activeCurrentMonth,
                items: items,
                accountMap: accountMap,
                accountNameMap: accountNameMap,
                onAdd: () => openMonthlyBankBalanceForm(
                  context,
                  yearMonth: activeCurrentMonth,
                ),
                onEdit: (item, accountName) => openMonthlyBankBalanceForm(
                  context,
                  yearMonth: item.yearMonth,
                  editItem: item,
                  accountNameText: accountName,
                ),
                onDelete: (item, accountName) => confirmDeleteMonthlyBankBalance(
                  context,
                  ref,
                  item,
                  accountName,
                ),
              );
            }

            return DesktopMonthlyBankBalanceScreen(
              months: months,
              currentMonth: activeCurrentMonth,
              items: items,
              accountMap: accountMap,
              accountNameMap: accountNameMap,
              onAdd: () => openMonthlyBankBalanceForm(
                context,
                yearMonth: activeCurrentMonth,
              ),
              onEdit: (item, accountName) => openMonthlyBankBalanceForm(
                context,
                yearMonth: item.yearMonth,
                editItem: item,
                accountNameText: accountName,
              ),
              onDelete: (item, accountName) => confirmDeleteMonthlyBankBalance(
                context,
                ref,
                item,
                accountName,
              ),
            );
          },
        );
      },
    );
  }
}

void openMonthlyBankBalanceForm(
  BuildContext context, {
  required String yearMonth,
  MonthlyBankBalance? editItem,
  String? accountNameText,
}) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => MonthlyBankBalanceDialog(
        yearMonth: yearMonth,
        editItem: editItem,
        accountNameText: accountNameText,
      ),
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
        constraints: const BoxConstraints(maxWidth: 520),
        child: MonthlyBankBalanceDialog(
          yearMonth: yearMonth,
          editItem: editItem,
          accountNameText: accountNameText,
        ),
      ),
    ),
  );
}

void confirmDeleteMonthlyBankBalance(
  BuildContext context,
  WidgetRef ref,
  MonthlyBankBalance item,
  String accountName,
) {
  if (context.isMobile) {
    MobileAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '$accountName의 ${item.yearMonth} 월말 데이터를 삭제하시겠습니까?',
      onDelete: () async {
        if (item.id != null) {
          try {
            await ref
                .read(monthlyBankBalanceProvider(item.yearMonth).notifier)
                .deleteBalance(item.id!);

            if (!context.mounted) return;
            AppSnackBar.showInfo(context, '월말 데이터가 삭제되었습니다.');
          } catch (e) {
            if (!context.mounted) return;
            AppSnackBar.showError(context, '삭제 실패: $e');
          }
        }
      },
    );
    return;
  }

  DesktopAppDialog.showDeleteConfirm(
    context,
    title: '삭제 확인',
    content: '$accountName의 ${item.yearMonth} 월말 데이터를 삭제하시겠습니까?',
    onDelete: () async {
      if (item.id != null) {
        try {
          await ref
              .read(monthlyBankBalanceProvider(item.yearMonth).notifier)
              .deleteBalance(item.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '월말 데이터가 삭제되었습니다.');
        } catch (e) {
          if (!context.mounted) return;
          AppSnackBar.showError(context, '삭제 실패: $e');
        }
      }
    },
  );
}