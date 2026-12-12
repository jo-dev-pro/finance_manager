import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/migrate/monthly_stock_balance_update.dart';
import '../../../core/migrate/print_monthly_close_price.dart';
import '../../../core/providers/onpop_invoked_provider.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/utils/stock_excel_export_service.dart';
import '../../../core/widgets/app_snackbar.dart';
import 'responsive_screens/desktop_all_menu_screen.dart';
import 'responsive_screens/mobile_all_menu_screen.dart';

class AllMenuScreen extends ConsumerStatefulWidget {
  const AllMenuScreen({super.key});

  @override
  ConsumerState<AllMenuScreen> createState() => _AllMenuScreenState();
}

class _AllMenuScreenState extends ConsumerState<AllMenuScreen> {
  bool _isSyncingStockBalances = false;

  Future<void> _handleSyncStockBalances(BuildContext context) async {
    if (_isSyncingStockBalances) return;

    setState(() => _isSyncingStockBalances = true);
    try {
      final updatedCount = await syncAllMismatchedStockBalances();
      if (!context.mounted) return;

      final message =
          updatedCount > 0
              ? '불일치 항목 $updatedCount건의 balance를 동기화했습니다.'
              : '동기화가 필요한 불일치 항목이 없습니다.';
      AppSnackBar.showInfo(context, message);
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, '평가액 동기화 실패: $e');
    } finally {
      if (mounted) {
        setState(() => _isSyncingStockBalances = false);
      }
    }
  }

  Future<void> _handleExportStockExcel(BuildContext context) async {
    try {
      final savedPath =
          await StockExcelExportService.exportAllStockDataToExcel();
      if (!context.mounted) return;
      AppSnackBar.showInfo(context, '엑셀 저장 완료: $savedPath');
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, '엑셀 내보내기 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop(result);
          return;
        }

        final router = GoRouter.of(context);
        if (router.canPop()) {
          router.pop(result);
          return;
        }

        await ref
            .read(jOnPopInvokedProvider.notifier)
            .handlePopInvoked(context);
      },
      child: context.isMobile
          ? MobileAllMenuScreen(
              isSyncingStockBalances: _isSyncingStockBalances,
              onSyncStockBalances: () => _handleSyncStockBalances(context),
              onPrintMonthlyClosePrices: () =>
                  printMonthlyClosePricesFromJune2026(ref),
              onExportStockExcel: () => _handleExportStockExcel(context),
            )
          : DesktopAllMenuScreen(
              isSyncingStockBalances: _isSyncingStockBalances,
              onSyncStockBalances: () => _handleSyncStockBalances(context),
              onPrintMonthlyClosePrices: () =>
                  printMonthlyClosePricesFromJune2026(ref),
              onExportStockExcel: () => _handleExportStockExcel(context),
            ),
    );
  }
}