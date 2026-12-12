import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../core/widgets/mobile/mobile_month_account_selector_header.dart';
import '../../../providers/account/account_name_provider.dart';
import '../../../providers/account/account_provider.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/monthly_data/monthly_pension_account_balance_provider.dart';
import '../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../../../providers/pension/pension_product_provider.dart';
import '../../../providers/pension/pension_provider.dart';
import 'responsive_screens/desktop_monthly_pension_summary_screen.dart';
import 'responsive_screens/mobile_monthly_pension_summary_screen.dart';

class MonthlyPensionSummaryScreen extends ConsumerStatefulWidget {
  final Object? extra;

  const MonthlyPensionSummaryScreen({super.key, this.extra});

  @override
  ConsumerState<MonthlyPensionSummaryScreen> createState() =>
      _MonthlyPensionSummaryScreenState();
}

class _MonthlyPensionSummaryScreenState
    extends ConsumerState<MonthlyPensionSummaryScreen> {
  bool _initializedFromExtra = false;
  String? _initialMonth;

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
  void initState() {
    super.initState();

    String? initialAccountId;
    if (widget.extra is Map<String, dynamic>) {
      final map = widget.extra as Map<String, dynamic>;
      _initialMonth = map['yearMonth'] as String?;
      initialAccountId = map['accountId'] as String?;
    } else if (widget.extra is String) {
      _initialMonth = widget.extra as String;
    }

    if (initialAccountId != null) {
      Future.microtask(() {
        if (!mounted || _initializedFromExtra) return;
        _initializedFromExtra = true;
        ref
            .read(selectedPensionAccountFilterProvider.notifier)
            .setFilter(initialAccountId);
      });
    } else {
      _initializedFromExtra = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedYearMonthProvider);
    final selectedAccountId = ref.watch(selectedPensionAccountFilterProvider);

    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final productsAsync = ref.watch(pensionProductProvider);
    final availableMonthsAsync = ref.watch(availableYearMonthsProvider);

    return availableMonthsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text(
            '데이터를 불러오지 못했습니다: $err',
            style: AppTextStyles.body(context, color: Colors.red.shade600),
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
                : (_initialMonth != null && months.contains(_initialMonth))
                    ? _initialMonth!
                    : months.first;

        if (selectedMonth == null || !months.contains(selectedMonth)) {
          Future.microtask(() {
            if (!mounted) return;
            ref
                .read(selectedYearMonthProvider.notifier)
                .select(activeCurrentMonth);
          });
        }

        final lastMonth = _getLastYearMonth(activeCurrentMonth);

        final items =
            ref.watch(monthlyPensionBalanceProvider(activeCurrentMonth)).value ??
                [];
        final lastItems =
            ref.watch(monthlyPensionBalanceProvider(lastMonth)).value ?? [];

        final accountBalances = ref
                .watch(monthlyPensionAccountBalanceProvider(activeCurrentMonth))
                .value ??
            [];
        final lastAccountBalances = ref
                .watch(monthlyPensionAccountBalanceProvider(lastMonth))
                .value ??
            [];

        final accounts = accountsAsync.value ?? [];
        final accountNames = accountNamesAsync.value ?? [];
        final products = productsAsync.value ?? [];

        final accountMap = {for (var a in accounts) a.id!: a};
        final accountNameMap = {for (var an in accountNames) an.id: an};
        final productMap = {for (var p in products) p.id!: p.productName};
        final accountBalanceMap = {
          for (var ab in accountBalances) ab.accountId: ab,
        };

        final pensionAccounts = accounts
            .where((a) => a.accountType.trim() == '연금' && a.status == '활동')
            .toList();

        final isValidAccountId = selectedAccountId == null ||
            pensionAccounts.any((acc) => acc.id == selectedAccountId);
        final currentDropdownValue = isValidAccountId ? selectedAccountId : null;

        final filteredAccountBalances = currentDropdownValue == null
            ? accountBalances
            : accountBalances
                .where((ab) => ab.accountId == currentDropdownValue)
                .toList();

        final filteredPensionItems = currentDropdownValue == null
            ? items
            : items
                .where((item) => item.accountId == currentDropdownValue)
                .toList();

        final lastFilteredAccountBalances = currentDropdownValue == null
            ? lastAccountBalances
            : lastAccountBalances
                .where((ab) => ab.accountId == currentDropdownValue)
                .toList();

        final lastFilteredPensionItems = currentDropdownValue == null
            ? lastItems
            : lastItems
                .where((item) => item.accountId == currentDropdownValue)
                .toList();

        double totalPensionBalance = 0;
        double totalPensionPrincipal = 0;
        double totalCashBalance = 0;
        double totalMonthlyWithdrawal = 0;
        double totalCumulativeWithdrawal = 0;

        for (var b in filteredPensionItems) {
          totalPensionBalance += b.balance;
        }

        for (var ab in filteredAccountBalances) {
          totalCashBalance += ab.cashBalance;
          totalMonthlyWithdrawal += ab.monthlyWithdrawal;
          totalCumulativeWithdrawal += ab.totalWithdrawal;
          totalPensionPrincipal += ab.principal;
        }

        final grandTotalBalance = totalPensionBalance + totalCashBalance;
        final totalProfit = (grandTotalBalance + totalCumulativeWithdrawal) -
            totalPensionPrincipal;
        final totalReturnRate = totalPensionPrincipal > 0
            ? (totalProfit / totalPensionPrincipal) * 100
            : 0.0;

        final lastTotalPensionBalance = lastFilteredPensionItems.fold<double>(
          0.0,
          (sum, item) => sum + item.balance,
        );
        final lastTotalCashBalance = lastFilteredAccountBalances.fold<double>(
          0.0,
          (sum, ab) => sum + ab.cashBalance,
        );
        final lastGrandTotalBalance =
            lastTotalPensionBalance + lastTotalCashBalance;
        final summaryDiffFromLastMonth =
            grandTotalBalance - lastGrandTotalBalance;

        void onMonthChanged(String val) =>
            ref.read(selectedYearMonthProvider.notifier).select(val);
        void onAccountChanged(String? val) => ref
            .read(selectedPensionAccountFilterProvider.notifier)
            .setFilter(val);

        if (context.isMobile) {
          final mobileAccountItems = pensionAccounts.map((account) {
            final accId = account.id ?? '';
            final nameObj = accountNameMap[account.accountNameId];
            final accName = nameObj?.accountName ?? '계좌';
            return MobileMonthAccountSelectorItem(
              value: accId,
              label: accName,
              logoUrl: account.logoUrl,
            );
          }).toList();

          return MobileMonthlyPensionSummaryScreen(
            months: months,
            currentMonth: activeCurrentMonth,
            selectedAccountValue: currentDropdownValue,
            accountFilterItems: mobileAccountItems,
            pensionAccounts: pensionAccounts,
            accountNameMap: accountNameMap,
            accountBalanceMap: accountBalanceMap,
            accountMap: accountMap,
            productMap: productMap,
            filteredPensionItems: filteredPensionItems,
            lastItems: lastItems,
            grandTotalBalance: grandTotalBalance,
            totalPensionPrincipal: totalPensionPrincipal,
            totalProfit: totalProfit,
            totalReturnRate: totalReturnRate,
            totalCashBalance: totalCashBalance,
            totalMonthlyWithdrawal: totalMonthlyWithdrawal,
            totalCumulativeWithdrawal: totalCumulativeWithdrawal,
            summaryDiffFromLastMonth: summaryDiffFromLastMonth,
            onMonthChanged: onMonthChanged,
            onAccountChanged: onAccountChanged,
          );
        }

        final desktopAccountItems = pensionAccounts.map((account) {
          final accId = account.id ?? '';
          final nameObj = accountNameMap[account.accountNameId];
          final accName = nameObj?.accountName ?? '계좌';
          return DesktopMonthAccountSelectorItem(
            value: accId,
            label: accName,
            logoUrl: account.logoUrl,
          );
        }).toList();

        return DesktopMonthlyPensionSummaryScreen(
          months: months,
          currentMonth: activeCurrentMonth,
          selectedAccountValue: currentDropdownValue,
          accountFilterItems: desktopAccountItems,
          pensionAccounts: pensionAccounts,
          accountNameMap: accountNameMap,
          accountBalanceMap: accountBalanceMap,
          accountMap: accountMap,
          productMap: productMap,
          filteredPensionItems: filteredPensionItems,
          lastItems: lastItems,
          grandTotalBalance: grandTotalBalance,
          totalPensionPrincipal: totalPensionPrincipal,
          totalProfit: totalProfit,
          totalReturnRate: totalReturnRate,
          totalCashBalance: totalCashBalance,
          totalMonthlyWithdrawal: totalMonthlyWithdrawal,
          totalCumulativeWithdrawal: totalCumulativeWithdrawal,
          summaryDiffFromLastMonth: summaryDiffFromLastMonth,
          onMonthChanged: onMonthChanged,
          onAccountChanged: onAccountChanged,
        );
      },
    );
  }
}