import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/onpop_invoked_provider.dart';
import '../../../core/router/app_router_path.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/monthly_data/monthly_pension_account_balance_provider.dart';
import '../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../../../providers/pension/pension_provider.dart';
import 'responsive_screens/desktop_pension_screen.dart';
import 'responsive_screens/mobile_pension_screen.dart';

class PensionScreen extends ConsumerStatefulWidget {
  const PensionScreen({super.key});

  @override
  ConsumerState<PensionScreen> createState() => _PensionScreenState();
}

class _PensionScreenState extends ConsumerState<PensionScreen> {
  final List<Color> _chartColors = [
    Colors.indigo,
    Colors.teal,
    Colors.orange,
    Colors.deepPurple,
    Colors.blue,
    Colors.pink,
  ];

  String _getLastYearMonth(String currentYearMonth) {
    try {
      final parts = currentYearMonth.split('-');
      final int year = int.parse(parts[0]);
      final int month = int.parse(parts[1]);
      final DateTime lastMonthDate = DateTime(year, month - 1, 1);
      return DateFormat('yyyy-MM').format(lastMonthDate);
    } catch (_) {
      return currentYearMonth;
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableMonthsAsync = ref.watch(availableYearMonthsProvider);
    final selectedMonth = ref.watch(selectedYearMonthProvider);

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
      child: availableMonthsAsync.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (err, _) => Scaffold(
          body: Center(
            child: Text(
              '데이터 실패: $err',
              style: AppTextStyles.body(context, color: context.errorColor),
            ),
          ),
        ),
        data: (months) {
          if (months.isEmpty) {
            return Scaffold(
              body: Center(
                child: Text(
                  '등록된 연금 데이터가 없습니다.',
                  style: AppTextStyles.body(context, color: Colors.grey),
                ),
              ),
            );
          }

          final activeCurrentMonth =
              (selectedMonth != null && months.contains(selectedMonth))
                  ? selectedMonth
                  : months.first;

          final lastMonth = _getLastYearMonth(activeCurrentMonth);

          final balancesAsync = ref.watch(
            monthlyPensionBalanceProvider(activeCurrentMonth),
          );
          final lastBalancesAsync = ref.watch(
            monthlyPensionBalanceProvider(lastMonth),
          );

          final accountBalancesAsync = ref.watch(
            monthlyPensionAccountBalanceProvider(activeCurrentMonth),
          );
          final lastAccountBalancesAsync = ref.watch(
            monthlyPensionAccountBalanceProvider(lastMonth),
          );

          return balancesAsync.when(
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Scaffold(
              body: Center(
                child: Text(
                  '오류: $err',
                  style: AppTextStyles.body(context, color: context.errorColor),
                ),
              ),
            ),
            data: (balances) {
              final accountBalances = accountBalancesAsync.value ?? [];
              final lastBalances = lastBalancesAsync.value ?? [];
              final lastAccountBalances = lastAccountBalancesAsync.value ?? [];

              final productBalanceSum = balances.fold<double>(
                0.0,
                (sum, item) => sum + item.balance,
              );

              final accountPrincipalSum = accountBalances.fold<double>(
                0.0,
                (sum, item) => sum + item.principal,
              );

              final totalAccountWithdrawalSum = accountBalances.fold<double>(
                0.0,
                (sum, item) => sum + item.totalWithdrawal,
              );

              final accountCashSum = accountBalances.fold<double>(
                0.0,
                (sum, item) => sum + item.cashBalance,
              );

              final totalBalance = productBalanceSum + accountCashSum;
              final totalPrincipal = accountPrincipalSum;

              final totalProfitOrLoss =
                  (totalBalance + totalAccountWithdrawalSum) - totalPrincipal;

              final totalReturnRate =
                  totalPrincipal > 0
                      ? (totalProfitOrLoss / totalPrincipal) * 100
                      : 0.0;

              final lastProductSum = lastBalances.fold<double>(
                0.0,
                (sum, item) => sum + item.balance,
              );
              final lastCashSum = lastAccountBalances.fold<double>(
                0.0,
                (sum, item) => sum + item.cashBalance,
              );
              final lastTotalBalance = lastProductSum + lastCashSum;

              void onMonthlyPensionTap() {
                context.push(
                  AppRoutePath.monthlyPensionBalance,
                  extra: activeCurrentMonth,
                );
              }

              void onSummaryTap() {
                ref
                    .read(selectedPensionAccountFilterProvider.notifier)
                    .clear();
                context.push(
                  AppRoutePath.monthlyPensionSummary,
                  extra: activeCurrentMonth,
                );
              }

              void onAccountTap(String accountId) {
                ref
                    .read(selectedPensionAccountFilterProvider.notifier)
                    .setFilter(accountId);
                context.push(
                  AppRoutePath.monthlyPensionSummary,
                  extra: {
                    'yearMonth': activeCurrentMonth,
                    'accountId': accountId,
                  },
                );
              }

              if (context.isMobile) {
                return MobilePensionScreen(
                  months: months,
                  currentMonth: activeCurrentMonth,
                  lastMonth: lastMonth,
                  totalBalance: totalBalance,
                  totalPrincipal: totalPrincipal,
                  totalProfitOrLoss: totalProfitOrLoss,
                  totalReturnRate: totalReturnRate,
                  diffFromLastMonth: totalBalance - lastTotalBalance,
                  totalAccountWithdrawalSum: totalAccountWithdrawalSum,
                  chartColors: _chartColors,
                  onMonthlyPensionTap: onMonthlyPensionTap,
                  onSummaryTap: onSummaryTap,
                  onAccountTap: onAccountTap,
                );
              }

              return DesktopPensionScreen(
                months: months,
                currentMonth: activeCurrentMonth,
                lastMonth: lastMonth,
                totalBalance: totalBalance,
                totalPrincipal: totalPrincipal,
                totalProfitOrLoss: totalProfitOrLoss,
                totalReturnRate: totalReturnRate,
                diffFromLastMonth: totalBalance - lastTotalBalance,
                totalAccountWithdrawalSum: totalAccountWithdrawalSum,
                chartColors: _chartColors,
                onMonthlyPensionTap: onMonthlyPensionTap,
                onSummaryTap: onSummaryTap,
                onAccountTap: onAccountTap,
              );
            },
          );
        },
      ),
    );
  }
}