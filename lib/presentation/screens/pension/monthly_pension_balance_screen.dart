import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../core/widgets/mobile/mobile_month_account_selector_header.dart';
import '../../../models/monthly_data/monthly_pension_balance.dart';
import '../../../providers/account/account_name_provider.dart';
import '../../../providers/account/account_provider.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../../../providers/pension/pension_product_provider.dart';
import '../../../providers/pension/pension_provider.dart';
import 'responsive_screens/desktop_monthly_pension_balance_screen.dart';
import 'responsive_screens/mobile_monthly_pension_balance_screen.dart';
import 'widgets/monthly_pension_balance_dialog.dart';

class MonthlyPensionBalanceScreen extends ConsumerWidget {
  final String? initialYearMonth;

  const MonthlyPensionBalanceScreen({super.key, this.initialYearMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedYearMonthProvider);
    final targetMonth = selectedMonth ??
        initialYearMonth ??
        DateFormat('yyyy-MM').format(DateTime.now());

    final selectedAccountId = ref.watch(selectedPensionAccountFilterProvider);

    final balancesAsync = ref.watch(monthlyPensionBalanceProvider(targetMonth));
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final productsAsync = ref.watch(pensionProductProvider);
    final availableMonthsAsync = ref.watch(availableYearMonthsProvider);

    return Scaffold(
      body: availableMonthsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text(
            '데이터를 불러오지 못했습니다: $err',
            style: AppTextStyles.body(context, color: Colors.red.shade600),
          ),
        ),
        data: (months) {
          if (months.isEmpty) {
            return Center(
              child: Text(
                '등록된 연금 데이터가 없습니다.',
                style: AppTextStyles.body(context, color: Colors.grey),
              ),
            );
          }

          final activeCurrentMonth =
              (selectedMonth != null && months.contains(selectedMonth))
                  ? selectedMonth
                  : months.first;

          if (selectedMonth == null || !months.contains(selectedMonth)) {
            Future.microtask(() {
              ref
                  .read(selectedYearMonthProvider.notifier)
                  .select(activeCurrentMonth);
            });
          }

          final accounts = accountsAsync.value ?? [];
          final accountNames = accountNamesAsync.value ?? [];
          final products = productsAsync.value ?? [];
          final items = balancesAsync.value ?? [];

          final accountMap = {for (var a in accounts) a.id!: a};
          final accountNameMap = {for (var an in accountNames) an.id: an};
          final productMap = {for (var p in products) p.id!: p.productName};

          final pensionAccounts = accounts
              .where((a) => a.accountType.trim() == '연금' && a.status == '활동')
              .toList();

          final isValidAccountId = selectedAccountId == null ||
              pensionAccounts.any((acc) => acc.id == selectedAccountId);
          final currentDropdownValue = isValidAccountId ? selectedAccountId : null;

          final filteredItems = currentDropdownValue == null
              ? items
              : items
                  .where((item) => item.accountId == currentDropdownValue)
                  .toList();

          void onAdd() => openMonthlyPensionBalanceForm(
                context,
                yearMonth: activeCurrentMonth,
              );
          void onMonthChanged(String val) =>
              ref.read(selectedYearMonthProvider.notifier).select(val);
          void onAccountChanged(String? val) => ref
              .read(selectedPensionAccountFilterProvider.notifier)
              .setFilter(val);
          void onEdit(MonthlyPensionBalance item) => openMonthlyPensionBalanceForm(
                context,
                yearMonth: item.yearMonth,
                editItem: item,
              );
          void onDelete(MonthlyPensionBalance item, String displayName) =>
              confirmDeleteMonthlyPensionBalance(
                context,
                ref,
                item,
                displayName,
              );

          if (context.isMobile) {
            final mobileFilterItems = pensionAccounts.map((acc) {
              final accId = acc.id ?? '';
              final nameObj = accountNameMap[acc.accountNameId];
              final accName = nameObj?.accountName ?? '계좌';
              return MobileMonthAccountSelectorItem(
                value: accId,
                label: accName,
                logoUrl: acc.logoUrl,
              );
            }).toList();

            return MobileMonthlyPensionBalanceScreen(
              months: months,
              currentMonth: activeCurrentMonth,
              selectedAccountValue: currentDropdownValue,
              accountFilterItems: mobileFilterItems,
              filteredItems: filteredItems,
              accountMap: accountMap,
              accountNameMap: accountNameMap,
              productMap: productMap,
              onAdd: onAdd,
              onMonthChanged: onMonthChanged,
              onAccountChanged: onAccountChanged,
              onEdit: onEdit,
              onDelete: onDelete,
            );
          }

          final desktopFilterItems = pensionAccounts.map((acc) {
            final accId = acc.id ?? '';
            final nameObj = accountNameMap[acc.accountNameId];
            final accName = nameObj?.accountName ?? '계좌';
            return DesktopMonthAccountSelectorItem(
              value: accId,
              label: accName,
              logoUrl: acc.logoUrl,
            );
          }).toList();

          return DesktopMonthlyPensionBalanceScreen(
            months: months,
            currentMonth: activeCurrentMonth,
            selectedAccountValue: currentDropdownValue,
            accountFilterItems: desktopFilterItems,
            filteredItems: filteredItems,
            accountMap: accountMap,
            accountNameMap: accountNameMap,
            productMap: productMap,
            onAdd: onAdd,
            onMonthChanged: onMonthChanged,
            onAccountChanged: onAccountChanged,
            onEdit: onEdit,
            onDelete: onDelete,
          );
        },
      ),
    );
  }
}

void openMonthlyPensionBalanceForm(
  BuildContext context, {
  required String yearMonth,
  MonthlyPensionBalance? editItem,
}) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => MonthlyPensionBalanceDialog(
        yearMonth: yearMonth,
        editItem: editItem,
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
        constraints: const BoxConstraints(maxWidth: 540),
        child: MonthlyPensionBalanceDialog(
          yearMonth: yearMonth,
          editItem: editItem,
        ),
      ),
    ),
  );
}

void confirmDeleteMonthlyPensionBalance(
  BuildContext context,
  WidgetRef ref,
  MonthlyPensionBalance item,
  String displayName,
) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        '삭제 확인',
        style: AppTextStyles.titleMedium(
          dialogContext,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        '$displayName의 ${item.yearMonth} 월말 데이터를 삭제하시겠습니까?',
        style: AppTextStyles.body(dialogContext),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(
            '취소',
            style: AppTextStyles.body(dialogContext),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () async {
            if (item.id != null) {
              await ref
                  .read(
                    monthlyPensionBalanceProvider(item.yearMonth).notifier,
                  )
                  .deleteBalance(item.id!);
            }
            if (dialogContext.mounted) Navigator.pop(dialogContext);
          },
          child: Text(
            '삭제',
            style: AppTextStyles.body(
              dialogContext,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}