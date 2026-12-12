import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../../core/widgets/mobile/mobile_month_account_selector_header.dart';
import '../../../../models/monthly_data/monthly_stock_balance.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../../../../providers/stock/stock_holding_item_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';
import 'responsive_screens/desktop_terminated_stock_items_screen.dart';
import 'responsive_screens/mobile_terminated_stock_items_screen.dart';

class TerminatedStockItemsScreen extends ConsumerStatefulWidget {
  const TerminatedStockItemsScreen({super.key});

  @override
  ConsumerState<TerminatedStockItemsScreen> createState() =>
      _TerminatedStockItemsScreenState();
}

class _TerminatedStockItemsScreenState
    extends ConsumerState<TerminatedStockItemsScreen> {
  String? _selectedAccountId;

  @override
  Widget build(BuildContext context) {
    final months = ref.watch(availableYearMonthsProvider).value ?? [];
    final holdings = ref.watch(stockHoldingItemProvider).value ?? [];
    final stockItems = ref.watch(stockItemProvider).value ?? [];
    final accounts = ref.watch(accountProvider).value ?? [];
    final accountNames = ref.watch(accountNameProvider).value ?? [];

    final stockAccounts = accounts
        .where((a) => a.accountType.trim() == '증권' && a.status == '활동')
        .toList();

    final isValidAccountId = _selectedAccountId == null ||
        stockAccounts.any((acc) => acc.id == _selectedAccountId);
    final currentAccountValue = isValidAccountId ? _selectedAccountId : null;

    final accountNameMap = {
      for (final an in accountNames)
        if (an.id != null) an.id!: an.accountName,
    };

    final terminatedHoldings = holdings.where((hi) {
      if (hi.isActive) return false;
      if (currentAccountValue != null && hi.accountId != currentAccountValue) {
        return false;
      }
      return true;
    }).toList();

    final stockNameMap = {
      for (final s in stockItems)
        if (s.id != null) s.id!: s.itemName,
    };
    final accountMap = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };

    final monthBalancesMap = <String, List<MonthlyStockBalance>>{
      for (final ym in months)
        ym: ref.watch(monthlyStockBalanceProvider(ym)).value ?? const [],
    };

    void handleAccountChanged(String? val) {
      setState(() {
        _selectedAccountId = val;
      });
    }

    if (context.isMobile) {
      final mobileFilterItems = stockAccounts.map((acc) {
        final accId = acc.id ?? '';
        final accName = accountNameMap[acc.accountNameId] ?? '계좌';
        final label = acc.financialInstitution.isNotEmpty
            ? '${acc.financialInstitution} - $accName'
            : accName;
        return MobileMonthAccountSelectorItem(
          value: accId,
          label: label,
          logoUrl: acc.logoUrl,
        );
      }).toList();

      return MobileTerminatedStockItemsScreen(
        currentAccountValue: currentAccountValue,
        accountFilterItems: mobileFilterItems,
        terminatedHoldings: terminatedHoldings,
        stockNameMap: stockNameMap,
        accountMap: accountMap,
        accountNameMap: accountNameMap,
        months: months,
        monthBalancesMap: monthBalancesMap,
        onAccountChanged: handleAccountChanged,
      );
    }

    final desktopFilterItems = stockAccounts.map((acc) {
      final accId = acc.id ?? '';
      final accName = accountNameMap[acc.accountNameId] ?? '계좌';
      final label = acc.financialInstitution.isNotEmpty
          ? '${acc.financialInstitution} - $accName'
          : accName;
      return DesktopMonthAccountSelectorItem(
        value: accId,
        label: label,
        logoUrl: acc.logoUrl,
      );
    }).toList();

    return DesktopTerminatedStockItemsScreen(
      currentAccountValue: currentAccountValue,
      accountFilterItems: desktopFilterItems,
      terminatedHoldings: terminatedHoldings,
      stockNameMap: stockNameMap,
      accountMap: accountMap,
      accountNameMap: accountNameMap,
      months: months,
      monthBalancesMap: monthBalancesMap,
      onAccountChanged: handleAccountChanged,
    );
  }
}