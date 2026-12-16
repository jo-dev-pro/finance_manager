import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../../core/widgets/desktop/desktop_monthly_account_seletor_header.dart';
import '../../../../core/widgets/mobile/mobile_app_dialog.dart';
import '../../../../core/widgets/mobile/mobile_monthly_account_seletor_header.dart';
import '../../../models/stock/monthly_stock_balance.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/stock/monthly_stock_balance_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';
import '../../../../providers/stock/stock_provider.dart';
import 'responsive_screens/desktop_monthly_stock_balance_screen.dart';
import 'responsive_screens/mobile_monthly_stock_balance_screen.dart';
import 'stock_trade_list_dialog.dart';
import 'widgets/monthly_stock_balance_dialog.dart';
import 'widgets/stock_trade_dialog.dart';

class MonthlyStockBalanceScreen extends ConsumerWidget {
  final String? initialYearMonth;

  const MonthlyStockBalanceScreen({super.key, this.initialYearMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedYearMonthProvider);
    final targetMonth = selectedMonth ??
        initialYearMonth ??
        DateFormat('yyyy-MM').format(DateTime.now());

    final selectedAccountId = ref.watch(selectedStockAccountFilterProvider);

    final balancesAsync = ref.watch(monthlyStockBalanceProvider(targetMonth));
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final stockItemsAsync = ref.watch(stockItemProvider);
    final availableMonthsAsync = ref.watch(availableYearMonthsProvider);

    return availableMonthsAsync.when(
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
      data: (months) {
        if (months.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text(
                '등록된 주식 데이터가 없습니다.',
                style: AppTextStyles.body(context, color: Colors.grey),
              ),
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
        final stockItems = stockItemsAsync.value ?? [];
        final items = balancesAsync.value ?? [];

        final accountMap = {for (var a in accounts) a.id!: a};
        final accountNameMap = {for (var an in accountNames) an.id: an};
        final stockItemMap = {for (var s in stockItems) s.id!: s};

        final stockAccounts = accounts
            .where(
              (a) => a.accountType.trim() == '증권' && a.status == '활동',
            )
            .toList();

        final isValidAccountId = selectedAccountId == null ||
            stockAccounts.any((acc) => acc.id == selectedAccountId);
        final currentDropdownValue = isValidAccountId ? selectedAccountId : null;

        final filteredItems = currentDropdownValue == null
            ? items
            : items
                .where((item) => item.accountId == currentDropdownValue)
                .toList();

        void handleAdd() => _showDialog(context, yearMonth: targetMonth);
        void handleAddTrade() => _showTradeDialog(
          context,
          yearMonth: activeCurrentMonth,
          accountId: currentDropdownValue,
        );
        void handleTradeTap(MonthlyStockBalance item) => _showTradeListDialog(
          context,
          yearMonth: item.yearMonth,
          accountId: item.accountId,
          stockItemId: item.stockItemId,
        );
        void handleEdit(MonthlyStockBalance item) =>
            _showDialog(context, yearMonth: item.yearMonth, editItem: item);
        void handleDelete(MonthlyStockBalance item, String displayName) =>
            _confirmDelete(context, ref, item, displayName);
        void handleMonthChanged(String val) =>
            ref.read(selectedYearMonthProvider.notifier).select(val);
        void handleAccountChanged(String? val) => ref
            .read(selectedStockAccountFilterProvider.notifier)
            .setFilter(val);

        if (context.isMobile) {
          final mobileAccountFilterItems = stockAccounts.map((account) {
            final accId = account.id ?? '';
            final nameObj = accountNameMap[account.accountNameId];
            final accName = nameObj?.accountName ?? '계좌';
            return MobileMonthAccountSelectorItem(
              value: accId,
              label: accName,
              logoUrl: account.logoUrl,
            );
          }).toList();

          return MobileMonthlyStockBalanceScreen(
            months: months,
            activeCurrentMonth: activeCurrentMonth,
            currentDropdownValue: currentDropdownValue,
            accountFilterItems: mobileAccountFilterItems,
            filteredItems: filteredItems,
            accountMap: accountMap,
            accountNameMap: accountNameMap,
            stockItemMap: stockItemMap,
            onAdd: handleAdd,
            onAddTrade: handleAddTrade,
            onTradeTap: handleTradeTap,
            onMonthChanged: handleMonthChanged,
            onAccountChanged: handleAccountChanged,
            onEdit: handleEdit,
            onDelete: handleDelete,
          );
        }

        final desktopAccountFilterItems = stockAccounts.map((account) {
          final accId = account.id ?? '';
          final nameObj = accountNameMap[account.accountNameId];
          final accName = nameObj?.accountName ?? '계좌';
          return DesktopMonthAccountSelectorItem(
            value: accId,
            label: accName,
            logoUrl: account.logoUrl,
          );
        }).toList();

        return DesktopMonthlyStockBalanceScreen(
          months: months,
          activeCurrentMonth: activeCurrentMonth,
          currentDropdownValue: currentDropdownValue,
          accountFilterItems: desktopAccountFilterItems,
          filteredItems: filteredItems,
          accountMap: accountMap,
          accountNameMap: accountNameMap,
          stockItemMap: stockItemMap,
          onAdd: handleAdd,
          onAddTrade: handleAddTrade,
          onTradeTap: handleTradeTap,
          onMonthChanged: handleMonthChanged,
          onAccountChanged: handleAccountChanged,
          onEdit: handleEdit,
          onDelete: handleDelete,
        );
      },
    );
  }

  void _showTradeDialog(
    BuildContext context, {
    required String yearMonth,
    String? accountId,
    String? stockItemId,
  }) {
    final child = StockTradeDialog(
      initialYearMonth: yearMonth,
      initialAccountId: accountId,
      initialStockItemId: stockItemId,
    );

    if (context.isMobile) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => child,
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
          constraints: const BoxConstraints(maxWidth: 520),
          child: child,
        ),
      ),
    );
  }

  void _showTradeListDialog(
    BuildContext context, {
    required String yearMonth,
    String? accountId,
    String? stockItemId,
  }) {
    final child = StockTradeListDialog(
      initialYearMonth: yearMonth,
      initialAccountId: accountId,
      initialStockItemId: stockItemId,
    );

    if (context.isMobile) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => child,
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
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 720),
          child: child,
        ),
      ),
    );
  }

  void _showDialog(
    BuildContext context, {
    required String yearMonth,
    MonthlyStockBalance? editItem,
  }) {
    if (context.isMobile) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => MonthlyStockBalanceDialog(
          yearMonth: yearMonth,
          editItem: editItem,
        ),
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
          constraints: const BoxConstraints(maxWidth: 520),
          child: MonthlyStockBalanceDialog(
            yearMonth: yearMonth,
            editItem: editItem,
          ),
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    MonthlyStockBalance item,
    String stockName,
  ) {
    if (item.id == null) return;

    final contentText = '$stockName의 ${item.yearMonth} 월말 데이터를 삭제하시겠습니까?';

    Future<void> deleteAction() async {
      try {
        await ref
            .read(monthlyStockBalanceProvider(item.yearMonth).notifier)
            .deleteBalance(item.id!);
        if (!context.mounted) return;
        AppSnackBar.showInfo(context, '월말 데이터가 삭제되었습니다.');
      } catch (e) {
        if (!context.mounted) return;
        AppSnackBar.showError(context, '삭제 실패: $e');
      }
    }

    if (context.isMobile) {
      MobileAppDialog.showDeleteConfirm(
        context,
        title: '삭제 확인',
        content: contentText,
        onDelete: deleteAction,
      );
      return;
    }

    DesktopAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: contentText,
      onDelete: deleteAction,
    );
  }
}