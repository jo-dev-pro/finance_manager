import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/desktop/desktop_app_dialog.dart';
import '../../../core/widgets/mobile/mobile_app_dialog.dart';
import '../../../models/investment/investment.dart';
import '../../../providers/investment/investment_provider.dart';
import 'responsive_screens/desktop_investment_screen.dart';
import 'responsive_screens/mobile_investment_screen.dart';
import 'widgets/investment_dialog.dart';

class InvestmentScreen extends ConsumerWidget {
  const InvestmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final investmentState = ref.watch(investmentProvider);

    return investmentState.when(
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
      data: (investments) {
        final totalAmount = investments.fold<double>(
          0,
          (sum, item) => sum + item.amount,
        );

        if (context.isMobile) {
          return MobileInvestmentScreen(
            investments: investments,
            totalAmount: totalAmount,
            onAdd: () => openInvestmentForm(context, null),
            onEdit: (item) => openInvestmentForm(context, item),
            onDelete: (item) => confirmDeleteInvestment(context, ref, item),
          );
        }

        return DesktopInvestmentScreen(
          investments: investments,
          totalAmount: totalAmount,
          onAdd: () => openInvestmentForm(context, null),
          onEdit: (item) => openInvestmentForm(context, item),
          onDelete: (item) => confirmDeleteInvestment(context, ref, item),
        );
      },
    );
  }
}

void openInvestmentForm(BuildContext context, Investment? investment) {
  if (context.isMobile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => InvestmentDialog(initialData: investment),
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
        child: InvestmentDialog(initialData: investment),
      ),
    ),
  );
}

void confirmDeleteInvestment(
  BuildContext context,
  WidgetRef ref,
  Investment investment,
) {
  if (investment.id == null) return;

  if (context.isMobile) {
    MobileAppDialog.showDeleteConfirm(
      context,
      title: '삭제 확인',
      content: '\'${investment.description}\' 내역을 삭제하시겠습니까?',
      onDelete: () async {
        try {
          await ref
              .read(investmentProvider.notifier)
              .deleteInvestment(investment.id!);

          if (!context.mounted) return;
          AppSnackBar.showInfo(context, '투자 내역이 삭제되었습니다.');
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
    content: '\'${investment.description}\' 내역을 삭제하시겠습니까?',
    onDelete: () async {
      try {
        await ref
            .read(investmentProvider.notifier)
            .deleteInvestment(investment.id!);

        if (!context.mounted) return;
        AppSnackBar.showInfo(context, '투자 내역이 삭제되었습니다.');
      } catch (e) {
        if (!context.mounted) return;
        AppSnackBar.showError(context, '삭제 실패: $e');
      }
    },
  );
}