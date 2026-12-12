import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/desktop/desktop_month_account_selector_header.dart';
import '../../../core/widgets/mobile/mobile_month_account_selector_header.dart';
import '../../../models/account/account.dart';
import '../../../models/monthly_data/monthly_pension_balance.dart';
import '../../../models/pension/pension_holding_product.dart';
import '../../../providers/account/account_name_provider.dart';
import '../../../providers/account/account_provider.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../../../providers/pension/pension_holding_product_provider.dart';
import '../../../providers/pension/pension_product_provider.dart';
import 'responsive_screens/desktop_terminated_pension_products_screen.dart';
import 'responsive_screens/mobile_terminated_pension_products_screen.dart';

class TerminatedPensionRowData {
  final PensionHoldingProduct holding;
  final String productName;
  final String accountName;
  final String? logoUrl;
  final String closedMonth;
  final double principal;
  final double totalSale;
  final double profit;
  final double returnRate;

  const TerminatedPensionRowData({
    required this.holding,
    required this.productName,
    required this.accountName,
    required this.logoUrl,
    required this.closedMonth,
    required this.principal,
    required this.totalSale,
    required this.profit,
    required this.returnRate,
  });
}

class TerminatedPensionProductsScreen extends ConsumerStatefulWidget {
  const TerminatedPensionProductsScreen({super.key});

  @override
  ConsumerState<TerminatedPensionProductsScreen> createState() =>
      _TerminatedPensionProductsScreenState();
}

class _TerminatedPensionProductsScreenState
    extends ConsumerState<TerminatedPensionProductsScreen> {
  String? _selectedAccountId;

  TerminatedPensionRowData _buildRowData({
    required PensionHoldingProduct hp,
    required List<String> months,
    required Map<String, String> productNameMap,
    required Map<String, Account> accountMap,
    required Map<String, String> accountNameMap,
    required Map<String, List<MonthlyPensionBalance>> monthBalancesMap,
  }) {
    final productName = productNameMap[hp.productId] ?? '알 수 없는 상품';
    final acc = accountMap[hp.accountId];
    final logoUrl = acc?.logoUrl;
    final accountName =
        acc != null ? (accountNameMap[acc.accountNameId] ?? '계좌') : '연금 계좌';

    String closedMonth = '-';
    MonthlyPensionBalance? closedRecord;

    for (final ym in months) {
      final list = monthBalancesMap[ym] ?? const [];
      for (final item in list) {
        if (item.accountId == hp.accountId &&
            item.productId == hp.productId &&
            item.balance == 0 &&
            item.monthlySale > 0) {
          closedRecord = item;
          closedMonth = ym;
          break;
        }
      }
      if (closedRecord != null) break;
    }

    if (closedRecord == null) {
      for (final ym in months) {
        final list = monthBalancesMap[ym] ?? const [];
        for (final item in list) {
          if (item.accountId == hp.accountId &&
              item.productId == hp.productId) {
            closedRecord = item;
            closedMonth = ym;
            break;
          }
        }
        if (closedRecord != null) break;
      }
    }

    final principal = closedRecord?.principal ?? 0.0;
    final totalSale = closedRecord?.totalSale ?? 0.0;
    final profit = totalSale - principal;
    final returnRate = principal > 0 ? (profit / principal) * 100 : 0.0;

    return TerminatedPensionRowData(
      holding: hp,
      productName: productName,
      accountName: accountName,
      logoUrl: logoUrl,
      closedMonth: closedMonth,
      principal: principal,
      totalSale: totalSale,
      profit: profit,
      returnRate: returnRate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final months = ref.watch(availableYearMonthsProvider).value ?? [];
    final holdings = ref.watch(pensionHoldingProductProvider).value ?? [];
    final products = ref.watch(pensionProductProvider).value ?? [];
    final accounts = ref.watch(accountProvider).value ?? [];
    final accountNames = ref.watch(accountNameProvider).value ?? [];

    final pensionAccounts = accounts
        .where(
          (a) =>
              (a.accountType.trim().contains('연금') ||
                  a.accountType.trim().contains('IRP') ||
                  a.accountType.trim().contains('DC')) &&
              a.status == '활동',
        )
        .toList();

    final isValidAccountId = _selectedAccountId == null ||
        pensionAccounts.any((acc) => acc.id == _selectedAccountId);
    final currentAccountValue = isValidAccountId ? _selectedAccountId : null;

    final accountNameMap = {
      for (final an in accountNames)
        if (an.id != null) an.id!: an.accountName,
    };

    final terminatedHoldings = holdings.where((hp) {
      if (hp.isActive) return false;
      if (currentAccountValue != null &&
          hp.accountId != currentAccountValue) {
        return false;
      }
      return true;
    }).toList();

    final productNameMap = {
      for (final p in products)
        if (p.id != null) p.id!: p.productName,
    };
    final accountMap = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };

    final monthBalancesMap = <String, List<MonthlyPensionBalance>>{
      for (final ym in months)
        ym: ref.watch(monthlyPensionBalanceProvider(ym)).value ?? const [],
    };

    final rows = terminatedHoldings
        .map(
          (hp) => _buildRowData(
            hp: hp,
            months: months,
            productNameMap: productNameMap,
            accountMap: accountMap,
            accountNameMap: accountNameMap,
            monthBalancesMap: monthBalancesMap,
          ),
        )
        .toList();

    void onAccountChanged(String? val) {
      setState(() {
        _selectedAccountId = val;
      });
    }

    if (context.isMobile) {
      final mobileAccountItems = pensionAccounts.map((acc) {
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

      return MobileTerminatedPensionProductsScreen(
        selectedAccountValue: currentAccountValue,
        accountFilterItems: mobileAccountItems,
        rows: rows,
        onAccountChanged: onAccountChanged,
      );
    }

    final desktopAccountItems = pensionAccounts.map((acc) {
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

    return DesktopTerminatedPensionProductsScreen(
      selectedAccountValue: currentAccountValue,
      accountFilterItems: desktopAccountItems,
      rows: rows,
      onAccountChanged: onAccountChanged,
    );
  }
}