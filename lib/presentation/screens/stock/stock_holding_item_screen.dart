import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../core/widgets/mobile/mobile_app_dialog.dart';
import '../../../models/stock/stock_holding_item.dart';
import '../../../providers/account/account_name_provider.dart';
import '../../../providers/account/account_provider.dart';
import '../../../providers/stock/stock_holding_item_provider.dart';
import '../../../providers/stock/stock_item_provider.dart';
import 'responsive_screens/desktop_stock_holding_item_screen.dart';
import 'responsive_screens/mobile_stock_holding_item_screen.dart';
import 'widgets/stock_holding_item_dialog.dart';

class StockHoldingItemScreen extends ConsumerStatefulWidget {
  const StockHoldingItemScreen({super.key});

  @override
  ConsumerState<StockHoldingItemScreen> createState() =>
      _StockHoldingItemScreenState();
}

class _StockHoldingItemScreenState
    extends ConsumerState<StockHoldingItemScreen> {
  String? _selectedAccountId;

  @override
  Widget build(BuildContext context) {
    final holdingItemsState = ref.watch(stockHoldingItemProvider);
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final stockItemsAsync = ref.watch(stockItemProvider);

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
        final accountNames = accountNamesAsync.value ?? [];
        final accountNameMap = {for (var an in accountNames) an.id: an};

        final targetAccounts = accounts.where((a) {
          final type = a.accountType.trim().toUpperCase();
          return (type.contains('증권') || type.contains('주식')) &&
              a.status == '활동';
        }).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        return holdingItemsState.when(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (e, st) => Scaffold(
            body: Center(
              child: Text(
                '데이터를 불러오는 중 오류가 발생했습니다:\n$e',
                style: AppTextStyles.body(context, color: context.errorColor),
              ),
            ),
          ),
          data: (items) {
            final stockItems = stockItemsAsync.value ?? [];
            final accountMap = {for (var a in accounts) a.id!: a};
            final stockMap = {for (var s in stockItems) s.id!: s};

            final filteredItems = _selectedAccountId == null
                ? items
                : items
                    .where((item) => item.accountId == _selectedAccountId)
                    .toList();

            final sortedItems = [...filteredItems]..sort((a, b) {
                final accA = accountMap[a.accountId];
                final accB = accountMap[b.accountId];
                final orderA = accA?.sortOrder ?? 999;
                final orderB = accB?.sortOrder ?? 999;
                return orderA.compareTo(orderB);
              });

            void onAdd() => openStockHoldingItemForm(context, null);
            void onEdit(StockHoldingItem item) =>
                openStockHoldingItemForm(context, item);
            void onDelete(StockHoldingItem item) =>
                confirmDeleteStockHoldingItem(context, ref, item);
            void onAccountChanged(String? newValue) {
              setState(() {
                _selectedAccountId = newValue;
              });
            }

            if (context.isMobile) {
              return MobileStockHoldingItemScreen(
                hasAnyItems: items.isNotEmpty,
                selectedAccountId: _selectedAccountId,
                targetAccounts: targetAccounts,
                accountNameMap: accountNameMap,
                accountMap: accountMap,
                stockMap: stockMap,
                sortedItems: sortedItems,
                onAccountChanged: onAccountChanged,
                onAdd: onAdd,
                onEdit: onEdit,
                onDelete: onDelete,
              );
            }

            return DesktopStockHoldingItemScreen(
              hasAnyItems: items.isNotEmpty,
              selectedAccountId: _selectedAccountId,
              targetAccounts: targetAccounts,
              accountNameMap: accountNameMap,
              accountMap: accountMap,
              stockMap: stockMap,
              sortedItems: sortedItems,
              onAccountChanged: onAccountChanged,
              onAdd: onAdd,
              onEdit: onEdit,
              onDelete: onDelete,
            );
          },
        );
      },
    );
  }
}

void openStockHoldingItemForm(BuildContext context, StockHoldingItem? item) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StockHoldingItemDialog(initialData: item),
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
        child: StockHoldingItemDialog(initialData: item),
      ),
    ),
  );
}

void confirmDeleteStockHoldingItem(
  BuildContext context,
  WidgetRef ref,
  StockHoldingItem item,
) {
  if (item.id == null) return;

  if (context.isMobile) {
    MobileAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '보유 주식 내역을 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref
              .read(stockHoldingItemProvider.notifier)
              .deleteStockHoldingItem(item.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '보유 주식 내역이 삭제되었습니다.');
        } catch (e) {
          if (!context.mounted) return;
          AppSnackBar.showError(context, '삭제 실패: $e');
        }
      },
    );
    return;
  }

  DesktopAppDialog.showDeleteConfirm(
    context,
    title: '삭제 확인',
    content: '보유 주식 내역을 삭제하시겠습니까?',
    onDelete: () async {
      try {
        await ref
            .read(stockHoldingItemProvider.notifier)
            .deleteStockHoldingItem(item.id!);

        if (!context.mounted) return;
        AppSnackBar.showInfo(context, '보유 주식 내역이 삭제되었습니다.');
      } catch (e) {
        if (!context.mounted) return;
        AppSnackBar.showError(context, '삭제 실패: $e');
      }
    },
  );
}