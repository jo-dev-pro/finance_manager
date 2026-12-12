import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../core/widgets/mobile/mobile_app_dialog.dart';
import '../../../models/pension/pension_product.dart';
import '../../../providers/pension/pension_product_provider.dart';
import 'responsive_screens/desktop_pension_product_screen.dart';
import 'responsive_screens/mobile_pension_product_screen.dart';
import 'widgets/pension_product_dialog.dart';

class PensionProductScreen extends ConsumerWidget {
  const PensionProductScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(pensionProductProvider);

    return productsState.when(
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
      data: (products) {
        void onAdd() => openPensionProductForm(context, null);
        void onEdit(PensionProduct item) => openPensionProductForm(context, item);
        void onDelete(PensionProduct item) =>
            confirmDeletePensionProduct(context, ref, item);

        if (context.isMobile) {
          return MobilePensionProductScreen(
            products: products,
            onAdd: onAdd,
            onEdit: onEdit,
            onDelete: onDelete,
          );
        }

        return DesktopPensionProductScreen(
          products: products,
          onAdd: onAdd,
          onEdit: onEdit,
          onDelete: onDelete,
        );
      },
    );
  }
}

void openPensionProductForm(BuildContext context, PensionProduct? product) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => PensionProductDialog(initialData: product),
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
        child: PensionProductDialog(initialData: product),
      ),
    ),
  );
}

void confirmDeletePensionProduct(
  BuildContext context,
  WidgetRef ref,
  PensionProduct product,
) {
  if (product.id == null) return;

  if (context.isMobile) {
    MobileAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '\'${product.productName}\' 연금상품을 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref
              .read(pensionProductProvider.notifier)
              .deletePensionProduct(product.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '연금상품이 삭제되었습니다.');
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
    content: '\'${product.productName}\' 연금상품을 삭제하시겠습니까?',
    onDelete: () async {
      try {
        await ref
            .read(pensionProductProvider.notifier)
            .deletePensionProduct(product.id!);

        if (!context.mounted) return;
        AppSnackBar.showInfo(context, '연금상품이 삭제되었습니다.');
      } catch (e) {
        if (!context.mounted) return;
        AppSnackBar.showError(context, '삭제 실패: $e');
      }
    },
  );
}