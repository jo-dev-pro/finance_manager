import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../core/widgets/mobile/mobile_app_dialog.dart';
import '../../../models/stock/stock_item.dart';
import '../../../providers/stock/stock_item_provider.dart';
import 'responsive_screens/desktop_stock_item_screen.dart';
import 'responsive_screens/mobile_stock_item_screen.dart';
import 'widgets/stock_item_dialog.dart';

class StockItemScreen extends ConsumerWidget {
  const StockItemScreen({super.key});

  String _resolveStockBadgeLabel(StockItem item) {
    final raw = item.yahooName?.trim();
    if (raw != null && raw.isNotEmpty) {
      return raw.toUpperCase();
    }

    final code = item.stockCode.trim().toUpperCase();
    if (code.startsWith('KRW-') || code.startsWith('USDT-')) {
      return 'UP';
    }
    if (RegExp(r'^[A-Z.-]+$').hasMatch(code)) {
      return 'US';
    }
    return 'KR';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockItemsState = ref.watch(stockItemProvider);

    return stockItemsState.when(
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
        void onAdd() => openStockItemForm(context, null);
        void onEdit(StockItem item) => openStockItemForm(context, item);
        void onDelete(StockItem item) => confirmDeleteStockItem(context, ref, item);

        if (context.isMobile) {
          return MobileStockItemScreen(
            items: items,
            badgeResolver: _resolveStockBadgeLabel,
            onAdd: onAdd,
            onEdit: onEdit,
            onDelete: onDelete,
          );
        }

        return DesktopStockItemScreen(
          items: items,
          badgeResolver: _resolveStockBadgeLabel,
          onAdd: onAdd,
          onEdit: onEdit,
          onDelete: onDelete,
        );
      },
    );
  }
}

void openStockItemForm(BuildContext context, StockItem? item) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StockItemDialog(initialData: item),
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
        child: StockItemDialog(initialData: item),
      ),
    ),
  );
}

void confirmDeleteStockItem(
  BuildContext context,
  WidgetRef ref,
  StockItem item,
) {
  if (item.id == null) return;

  if (context.isMobile) {
    MobileAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '\'${item.itemName}\' 종목을 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref.read(stockItemProvider.notifier).deleteStockItem(item.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '종목이 삭제되었습니다.');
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
    content: '\'${item.itemName}\' 종목을 삭제하시겠습니까?',
    onDelete: () async {
      try {
        await ref.read(stockItemProvider.notifier).deleteStockItem(item.id!);

        if (!context.mounted) return;
        AppSnackBar.showInfo(context, '종목이 삭제되었습니다.');
      } catch (e) {
        if (!context.mounted) return;
        AppSnackBar.showError(context, '삭제 실패: $e');
      }
    },
  );
}