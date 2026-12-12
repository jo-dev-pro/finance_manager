import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../core/widgets/mobile/mobile_app_dialog.dart';
import '../../../models/pension/pension_holding_product.dart';
import '../../../providers/account/account_name_provider.dart';
import '../../../providers/account/account_provider.dart';
import '../../../providers/pension/pension_holding_product_provider.dart';
import '../../../providers/pension/pension_product_provider.dart';
import 'responsive_screens/desktop_pension_holding_product_screen.dart';
import 'responsive_screens/mobile_pension_holding_product_screen.dart';
import 'widgets/pension_holding_product_dialog.dart';

class PensionHoldingProductScreen extends ConsumerStatefulWidget {
  const PensionHoldingProductScreen({super.key});

  @override
  ConsumerState<PensionHoldingProductScreen> createState() =>
      _PensionHoldingProductScreenState();
}

class _PensionHoldingProductScreenState
    extends ConsumerState<PensionHoldingProductScreen> {
  String? _selectedAccountId;

  @override
  Widget build(BuildContext context) {
    final accountProductsAsync = ref.watch(pensionHoldingProductProvider);
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final productsAsync = ref.watch(pensionProductProvider);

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

        final pensionAccounts = accounts.where((a) {
          final type = a.accountType.trim().toUpperCase();
          return (type.contains('연금') || type.contains('IRP')) &&
              a.status == '활동';
        }).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        return accountProductsAsync.when(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (e, st) => Scaffold(
            body: Center(
              child: Text(
                '데이터를 불러오는 중 오류가 발생했습니다:\n$e',
                style: AppTextStyles.body(
                  context,
                  color: context.errorColor,
                ),
              ),
            ),
          ),
          data: (accountProducts) {
            final products = productsAsync.value ?? [];
            final accountMap = {
              for (var acc in accounts) acc.id!: acc,
            };
            final productMap = {
              for (var prod in products) prod.id!: prod.productName,
            };

            final filteredAccountProducts = _selectedAccountId == null
                ? accountProducts
                : accountProducts
                    .where((item) => item.accountId == _selectedAccountId)
                    .toList();

            final sortedAccountProducts = [...filteredAccountProducts];
            sortedAccountProducts.sort((a, b) {
              final accA = accountMap[a.accountId];
              final accB = accountMap[b.accountId];
              final orderA = accA?.sortOrder ?? 999;
              final orderB = accB?.sortOrder ?? 999;
              return orderA.compareTo(orderB);
            });

            void onAdd() => openPensionHoldingProductForm(context, null);
            void onEdit(PensionHoldingProduct item) =>
                openPensionHoldingProductForm(context, item);
            void onDelete(PensionHoldingProduct item) =>
                confirmDeletePensionHoldingProduct(context, ref, item);
            void onAccountChanged(String? newValue) {
              setState(() {
                _selectedAccountId = newValue;
              });
            }

            if (context.isMobile) {
              return MobilePensionHoldingProductScreen(
                hasAnyProducts: accountProducts.isNotEmpty,
                selectedAccountId: _selectedAccountId,
                pensionAccounts: pensionAccounts,
                accountNameMap: accountNameMap,
                accountMap: accountMap,
                productMap: productMap,
                sortedAccountProducts: sortedAccountProducts,
                onAdd: onAdd,
                onAccountChanged: onAccountChanged,
                onEdit: onEdit,
                onDelete: onDelete,
              );
            }

            return DesktopPensionHoldingProductScreen(
              hasAnyProducts: accountProducts.isNotEmpty,
              selectedAccountId: _selectedAccountId,
              pensionAccounts: pensionAccounts,
              accountNameMap: accountNameMap,
              accountMap: accountMap,
              productMap: productMap,
              sortedAccountProducts: sortedAccountProducts,
              onAdd: onAdd,
              onAccountChanged: onAccountChanged,
              onEdit: onEdit,
              onDelete: onDelete,
            );
          },
        );
      },
    );
  }
}

void openPensionHoldingProductForm(
  BuildContext context,
  PensionHoldingProduct? item,
) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => PensionHoldingProductDialog(initialData: item),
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
        child: PensionHoldingProductDialog(initialData: item),
      ),
    ),
  );
}

void confirmDeletePensionHoldingProduct(
  BuildContext context,
  WidgetRef ref,
  PensionHoldingProduct item,
) {
  if (item.id == null) return;

  if (context.isMobile) {
    MobileAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '계좌별 연금 보유상품 정보를 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref
              .read(pensionHoldingProductProvider.notifier)
              .deletePensionHoldingProduct(item.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '보유상품 내역이 삭제되었습니다.');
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
    content: '계좌별 연금 보유상품 정보를 삭제하시겠습니까?',
    onDelete: () async {
      try {
        await ref
            .read(pensionHoldingProductProvider.notifier)
            .deletePensionHoldingProduct(item.id!);

        if (!context.mounted) return;
        AppSnackBar.showInfo(context, '보유상품 내역이 삭제되었습니다.');
      } catch (e) {
        if (!context.mounted) return;
        AppSnackBar.showError(context, '삭제 실패: $e');
      }
    },
  );
}