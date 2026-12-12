import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/desktop/desktop_monthly_account_seletor_header.dart';
import '../../../../core/widgets/mobile/mobile_monthly_account_seletor_header.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_account_balance_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';
import '../../../../providers/stock/stock_provider.dart';
import 'responsive_screens/desktop_monthly_stock_summary_screen.dart';
import 'responsive_screens/mobile_monthly_stock_summary_screen.dart';

class MonthlyStockSummaryScreen extends ConsumerStatefulWidget {
  final Object? extra;

  const MonthlyStockSummaryScreen({super.key, this.extra});

  @override
  ConsumerState<MonthlyStockSummaryScreen> createState() =>
      _MonthlyStockSummaryScreenState();
}

class _MonthlyStockSummaryScreenState
    extends ConsumerState<MonthlyStockSummaryScreen> {
  static const String _excludedAccountName = '지니';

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
            .read(selectedStockAccountFilterProvider.notifier)
            .setFilter(initialAccountId);
      });
    } else {
      _initializedFromExtra = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedYearMonthProvider);
    final selectedAccountId = ref.watch(selectedStockAccountFilterProvider);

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
            ref.watch(monthlyStockBalanceProvider(activeCurrentMonth)).value ??
                [];
        final lastItems =
            ref.watch(monthlyStockBalanceProvider(lastMonth)).value ?? [];

        final accountBalances = ref
                .watch(monthlyStockAccountBalanceProvider(activeCurrentMonth))
                .value ??
            [];
        final lastAccountBalances =
            ref.watch(monthlyStockAccountBalanceProvider(lastMonth)).value ??
                [];

        final accounts = accountsAsync.value ?? [];
        final accountNames = accountNamesAsync.value ?? [];
        final stockItems = stockItemsAsync.value ?? [];

        final accountMap = {for (var a in accounts) a.id!: a};
        final accountNameMap = {for (var an in accountNames) an.id: an};
        final stockItemMap = {for (var s in stockItems) s.id!: s};
        final accountBalanceMap = {
          for (var ab in accountBalances) ab.accountId: ab,
        };

        final genieAccountIds = accounts
            .where(
              (a) =>
                  a.id != null &&
                  accountNameMap[a.accountNameId]?.accountName.trim() ==
                      _excludedAccountName,
            )
            .map((a) => a.id!)
            .toSet();

        final stockAccounts = accounts
            .where(
              (a) => a.accountType.trim() == '증권' && a.status == '활동',
            )
            .toList();

        final isValidAccountId = selectedAccountId == null ||
            stockAccounts.any((acc) => acc.id == selectedAccountId);
        final currentDropdownValue = isValidAccountId ? selectedAccountId : null;

        final selectedAcc =
            currentDropdownValue != null ? accountMap[currentDropdownValue] : null;
        final isSingleOverseasAccount = selectedAcc?.isForeignCurrency ?? false;

        final filteredAccountBalances = currentDropdownValue == null
            ? accountBalances
                .where((ab) => !genieAccountIds.contains(ab.accountId))
                .toList()
            : accountBalances
                .where((ab) => ab.accountId == currentDropdownValue)
                .toList();

        final filteredStockItems = currentDropdownValue == null
            ? items
                .where(
                  (item) => !genieAccountIds.contains(item.accountId),
                )
                .toList()
            : items
                .where((item) => item.accountId == currentDropdownValue)
                .toList();

        final lastFilteredAccountBalances = currentDropdownValue == null
            ? lastAccountBalances
                .where((lab) => !genieAccountIds.contains(lab.accountId))
                .toList()
            : lastAccountBalances
                .where((ab) => ab.accountId == currentDropdownValue)
                .toList();

        final lastFilteredStockItems = currentDropdownValue == null
            ? lastItems
                .where(
                  (item) => !genieAccountIds.contains(item.accountId),
                )
                .toList()
            : lastItems
                .where((item) => item.accountId == currentDropdownValue)
                .toList();

        final exchangeRateMap = {
          for (var ab in accountBalances)
            ab.accountId:
                ((accountMap[ab.accountId]?.isForeignCurrency ?? false) &&
                        ab.exchangeRate > 0)
                    ? ab.exchangeRate
                    : 1.0,
        };
        final lastExchangeRateMap = {
          for (var lab in lastAccountBalances)
            lab.accountId:
                ((accountMap[lab.accountId]?.isForeignCurrency ?? false) &&
                        lab.exchangeRate > 0)
                    ? lab.exchangeRate
                    : 1.0,
        };

        double totalStockBalance = 0;
        double totalPrincipal = 0;
        double totalCashBalance = 0;
        double totalPayout = 0;
        double totalCumulativeWithdrawal = 0;

        double rawForeignStockBalance = 0;
        double rawForeignCashBalance = 0;

        final List<double> appliedExchangeRates = [];

        for (var item in filteredStockItems) {
          final rate = exchangeRateMap[item.accountId] ?? 1.0;
          final itemBalance = item.quantity * item.currentPrice;
          totalStockBalance += itemBalance * rate;
          totalPayout += item.totalPayout * rate;
          if (isSingleOverseasAccount) {
            rawForeignStockBalance += itemBalance;
          }
        }

        for (var ab in filteredAccountBalances) {
          final rate = exchangeRateMap[ab.accountId] ?? 1.0;
          totalCashBalance += ab.cashBalance * rate;
          totalPrincipal += ab.principal;
          totalCumulativeWithdrawal += ab.totalWithdrawal * rate;

          if (isSingleOverseasAccount) {
            rawForeignCashBalance += ab.cashBalance;
          }

          if ((accountMap[ab.accountId]?.isForeignCurrency ?? false) &&
              ab.exchangeRate > 1.0) {
            appliedExchangeRates.add(ab.exchangeRate);
          }
        }

        String? exchangeBadgeText;
        if (appliedExchangeRates.isNotEmpty) {
          final uniqueRates =
              appliedExchangeRates.map((r) => r.toStringAsFixed(2)).toSet();
          exchangeBadgeText = uniqueRates.length == 1
              ? '환율: ${uniqueRates.first}원'
              : '환율: ${uniqueRates.join(' / ')}원';
        }

        final grandTotalBalance = totalStockBalance + totalCashBalance;
        final rawForeignGrandTotal =
            rawForeignStockBalance + rawForeignCashBalance;

        final totalBalanceDisplayText = isSingleOverseasAccount
            ? '${grandTotalBalance.toCurrency(isForeign: false)} (${rawForeignGrandTotal.toCurrency(isForeign: true)})'
            : grandTotalBalance.toCurrency(isForeign: false);

        final totalProfit =
            (grandTotalBalance + totalPayout + totalCumulativeWithdrawal) -
                totalPrincipal;
        final totalReturnRate =
            totalPrincipal > 0 ? (totalProfit / totalPrincipal) * 100 : 0.0;

        final lastTotalStockBalance = lastFilteredStockItems.fold<double>(
          0.0,
          (sum, item) =>
              sum +
              ((item.quantity * item.currentPrice) *
                  (lastExchangeRateMap[item.accountId] ?? 1.0)),
        );
        final lastTotalCashBalance = lastFilteredAccountBalances.fold<double>(
          0.0,
          (sum, ab) =>
              sum +
              (ab.cashBalance * (lastExchangeRateMap[ab.accountId] ?? 1.0)),
        );
        final lastGrandTotalBalance =
            lastTotalStockBalance + lastTotalCashBalance;
        final summaryDiffFromLastMonth =
            grandTotalBalance - lastGrandTotalBalance;

        void onMonthChanged(String val) =>
            ref.read(selectedYearMonthProvider.notifier).select(val);
        void onAccountChanged(String? val) => ref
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

          return MobileMonthlyStockSummaryScreen(
            months: months,
            currentMonth: activeCurrentMonth,
            selectedAccountValue: currentDropdownValue,
            accountFilterItems: mobileAccountFilterItems,
            exchangeBadgeText: exchangeBadgeText,
            totalBalanceDisplayText: totalBalanceDisplayText,
            totalPrincipal: totalPrincipal,
            totalProfit: totalProfit,
            totalReturnRate: totalReturnRate,
            totalCashBalance: totalCashBalance,
            totalPayout: totalPayout,
            totalCumulativeWithdrawal: totalCumulativeWithdrawal,
            summaryDiffFromLastMonth: summaryDiffFromLastMonth,
            stockAccounts: stockAccounts,
            accountNameMap: accountNameMap,
            accountBalanceMap: accountBalanceMap,
            accountMap: accountMap,
            stockItemMap: stockItemMap,
            filteredStockItems: filteredStockItems,
            lastItems: lastItems,
            onMonthChanged: onMonthChanged,
            onAccountChanged: onAccountChanged,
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

        return DesktopMonthlyStockSummaryScreen(
          months: months,
          currentMonth: activeCurrentMonth,
          selectedAccountValue: currentDropdownValue,
          accountFilterItems: desktopAccountFilterItems,
          exchangeBadgeText: exchangeBadgeText,
          totalBalanceDisplayText: totalBalanceDisplayText,
          totalPrincipal: totalPrincipal,
          totalProfit: totalProfit,
          totalReturnRate: totalReturnRate,
          totalCashBalance: totalCashBalance,
          totalPayout: totalPayout,
          totalCumulativeWithdrawal: totalCumulativeWithdrawal,
          summaryDiffFromLastMonth: summaryDiffFromLastMonth,
          stockAccounts: stockAccounts,
          accountNameMap: accountNameMap,
          accountBalanceMap: accountBalanceMap,
          accountMap: accountMap,
          stockItemMap: stockItemMap,
          filteredStockItems: filteredStockItems,
          lastItems: lastItems,
          onMonthChanged: onMonthChanged,
          onAccountChanged: onAccountChanged,
        );
      },
    );
  }
}