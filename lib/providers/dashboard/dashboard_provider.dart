import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:intl/intl.dart';

import '../../core/providers/firestore_provider.dart';
import '../../core/utils/collection_name.dart';
import '../../core/utils/number_formatter.dart';
import '../account/account_name_provider.dart';
import '../account/account_provider.dart';
import '../monthly_data/monthly_bank_balance_provider.dart';
import '../monthly_data/monthly_pension_account_balance_provider.dart';
import '../monthly_data/monthly_stock_account_balance_provider.dart';

part 'dashboard_provider.g.dart';

@riverpod
Future<List<String>> availableYearMonths(Ref ref) async {
  final firestore = ref.watch(firestoreProvider);

  final bankSnap = await firestore.collection(monthlyBankBalanceDBName).get();
  final stockSnap = await firestore.collection(monthlyStockBalanceDBName).get();
  final pensionSnap =
      await firestore.collection(monthlyPensionBalanceDBName).get();
  final pensionAccountSnap =
      await firestore.collection(monthlyPensionAccountBalanceDBName).get();

  final Set<String> months = {};
  for (var doc in bankSnap.docs) {
    if (doc.data()['year_month'] != null) {
      months.add(doc.data()['year_month'] as String);
    }
  }
  for (var doc in stockSnap.docs) {
    if (doc.data()['year_month'] != null) {
      months.add(doc.data()['year_month'] as String);
    }
  }
  for (var doc in pensionSnap.docs) {
    if (doc.data()['year_month'] != null) {
      months.add(doc.data()['year_month'] as String);
    }
  }
  for (var doc in pensionAccountSnap.docs) {
    if (doc.data()['year_month'] != null) {
      months.add(doc.data()['year_month'] as String);
    }
  }

  final sortedList = months.toList()..sort((a, b) => b.compareTo(a));
  return sortedList;
}

@riverpod
class SelectedYearMonth extends _$SelectedYearMonth {
  @override
  String? build() {
    final monthsAsync = ref.watch(availableYearMonthsProvider);
    return monthsAsync.when(
      data: (months) => months.isNotEmpty ? months.first : null,
      loading: () => null,
      error: (_, __) => null,
    );
  }

  void select(String yearMonth) {
    state = yearMonth;
  }
}

class DashboardSummary {
  final String yearMonth;
  final double totalInvested;
  final double bankBalance;
  final double stockBalance;
  final double pensionBalance;
  final double diffFromLastMonth;

  // 💡 자산별 전월 대비 증감액 필드 추가
  final double bankDiffFromLastMonth;
  final double stockDiffFromLastMonth;
  final double pensionDiffFromLastMonth;

  double get totalValuation =>
      bankBalance + stockBalance; // 연금 포함 여부에 맞게 조정
      // bankBalance + stockBalance + pensionBalance; // 연금 포함 여부에 맞게 조정
  double get profitOrLoss => totalValuation - totalInvested;
  double get returnRate =>
      totalInvested > 0 ? (profitOrLoss / totalInvested) * 100 : 0.0;

  DashboardSummary({
    required this.yearMonth,
    required this.totalInvested,
    required this.bankBalance,
    required this.stockBalance,
    required this.pensionBalance,
    required this.diffFromLastMonth,
    required this.bankDiffFromLastMonth,
    required this.stockDiffFromLastMonth,
    required this.pensionDiffFromLastMonth,
  });
  int get totalInvestedInt => totalInvested.round();
  int get bankBalanceInt => bankBalance.round();
  int get stockBalanceInt => stockBalance.round();
  int get pensionBalanceInt => pensionBalance.round();
  int get totalValuationInt => totalValuation.round();
  int get profitOrLossInt => profitOrLoss.round();

  String get totalInvestedWon => totalInvestedInt.toWon();
  String get bankBalanceWon => bankBalanceInt.toWon();
  String get stockBalanceWon => stockBalanceInt.toWon();
  String get pensionBalanceWon => pensionBalanceInt.toWon();
  String get totalValuationWon => totalValuationInt.toWon();
}

String _getLastYearMonth(String currentYearMonth) {
  try {
    final parts = currentYearMonth.split('-');
    int year = int.parse(parts[0]);
    int month = int.parse(parts[1]);
    DateTime lastMonthDate = DateTime(year, month - 1, 1);
    return DateFormat('yyyy-MM').format(lastMonthDate);
  } catch (_) {
    return currentYearMonth;
  }
}

Future _calculateStockAssets(
  Ref ref,
  String yearMonth,
) async {
  const excludedAccountName = '지니';
  final firestore = ref.read(firestoreProvider);

  final accountBalances = await ref.watch(
    monthlyStockAccountBalanceProvider(yearMonth).future,
  );

  final accounts = await ref.watch(accountProvider.future);
  final accountNames = await ref.watch(accountNameProvider.future);

  final accountMap = {
    for (var a in accounts)
      if (a.id != null) a.id!: a,
  };
  final accountNameMap = {for (var an in accountNames) an.id: an};

  final genieAccountIds =
      accounts
          .where(
            (a) =>
                a.id != null &&
                accountNameMap[a.accountNameId]?.accountName.trim() ==
                    excludedAccountName,
          )
          .map((a) => a.id!)
          .toSet();

  final filteredAccountBalances =
      accountBalances
          .where((ab) => !genieAccountIds.contains(ab.accountId))
          .toList();

  final Map<String, double> exchangeRateMap = {};
  final Set<String> overseasAccountIds = {};

  for (var ab in filteredAccountBalances) {
    final acc = accountMap[ab.accountId];

    // 💡 Account 모델의 currency 기반 isForeignCurrency 필드 참조
    final isOverseas = acc?.isForeignCurrency ?? false;
    if (isOverseas) {
      overseasAccountIds.add(ab.accountId);
      exchangeRateMap[ab.accountId] =
          (ab.exchangeRate > 1.0) ? ab.exchangeRate : 1300.0;
    } else {
      exchangeRateMap[ab.accountId] = 1.0;
    }
  }

  double cashTotal = 0;
  for (var ab in filteredAccountBalances) {
    final cash = ab.cashBalance;
    final isOverseas = overseasAccountIds.contains(ab.accountId);
    final rate = exchangeRateMap[ab.accountId] ?? 1.0;

    if (isOverseas) {
      cashTotal += cash * rate;
    } else {
      cashTotal += cash;
    }
  }

  final stockSnap =
      await firestore
          .collection(monthlyStockBalanceDBName)
          .where('year_month', isEqualTo: yearMonth)
          .get();

  double stockBalanceTotal = 0;
  for (var doc in stockSnap.docs) {
    final data = doc.data();
    final accountId = data['account_id'] as String? ?? '';
    if (genieAccountIds.contains(accountId)) continue;

    final balance = ((data['balance'] ?? 0) as num).toDouble();
    final isOverseas = overseasAccountIds.contains(accountId);
    final rate = exchangeRateMap[accountId] ?? 1.0;

    if (isOverseas) {
      stockBalanceTotal += balance * rate;
    } else {
      stockBalanceTotal += balance;
    }
  }

  // 💡 소수점 반올림 처리 적용
  final finalStockBalance = (stockBalanceTotal + cashTotal).roundToDouble();

  return <String, double>{'stockBalance': finalStockBalance};
}

@Riverpod(keepAlive: true)
Future<DashboardSummary> dashboardSummary(Ref ref) async {
  String? selectedMonth = ref.watch(selectedYearMonthProvider);

  if (selectedMonth == null) {
    final availableMonths = await ref.watch(availableYearMonthsProvider.future);
    if (availableMonths.isNotEmpty) {
      selectedMonth = availableMonths.first;
    } else {
      return DashboardSummary(
        yearMonth: '',
        totalInvested: 0,
        bankBalance: 0,
        stockBalance: 0,
        pensionBalance: 0,
        diffFromLastMonth: 0,
        bankDiffFromLastMonth: 0,
        stockDiffFromLastMonth: 0,
        pensionDiffFromLastMonth: 0,
      );
    }
  }

  final firestore = ref.watch(firestoreProvider);

  final investSnap = await firestore.collection(investmentDBName).get();
  final totalInvested = investSnap.docs.fold<double>(
    0,
    (sum, doc) => sum + ((doc.data()['amount'] ?? 0) as num).toDouble(),
  );

  // --- 1. 현재 월 자산 계산 ---
  final bankBalances = await ref.watch(
    monthlyBankBalanceProvider(selectedMonth).future,
  );
  final bankBalance = bankBalances.fold<double>(
    0.0,
    (sum, item) => sum + item.balance,
  );

  final stockAssets = await _calculateStockAssets(ref, selectedMonth);
  final stockBalance = stockAssets['stockBalance'] ?? 0.0;

  final pensionSnap =
      await firestore
          .collection(monthlyPensionBalanceDBName)
          .where('year_month', isEqualTo: selectedMonth)
          .get();
  final pensionProductBalance = pensionSnap.docs.fold<double>(
    0,
    (sum, doc) => sum + ((doc.data()['balance'] ?? 0) as num).toDouble(),
  );

  final pensionAccountBalances = await ref.watch(
    monthlyPensionAccountBalanceProvider(selectedMonth).future,
  );
  final pensionCashBalance = pensionAccountBalances.fold<double>(
    0.0,
    (sum, item) => sum + item.cashBalance,
  );
  final pensionBalance = pensionProductBalance + pensionCashBalance;

  // --- 2. 전월 자산 계산 ---
  final lastMonth = _getLastYearMonth(selectedMonth);

  final lastBankBalances = await ref.watch(
    monthlyBankBalanceProvider(lastMonth).future,
  );
  final lastBankBalance = lastBankBalances.fold<double>(
    0.0,
    (sum, item) => sum + item.balance,
  );

  final lastStockAssets = await _calculateStockAssets(ref, lastMonth);
  final lastStockBalance = lastStockAssets['stockBalance'] ?? 0.0;

  final lastPensionSnap =
      await firestore
          .collection(monthlyPensionBalanceDBName)
          .where('year_month', isEqualTo: lastMonth)
          .get();
  final lastPensionProductBalance = lastPensionSnap.docs.fold<double>(
    0,
    (sum, doc) => sum + ((doc.data()['balance'] ?? 0) as num).toDouble(),
  );

  final lastPensionAccountBalances = await ref.watch(
    monthlyPensionAccountBalanceProvider(lastMonth).future,
  );
  final lastPensionCashBalance = lastPensionAccountBalances.fold<double>(
    0.0,
    (sum, item) => sum + item.cashBalance,
  );
  final lastPensionBalance = lastPensionProductBalance + lastPensionCashBalance;

  // --- 3. 증감액(Diff) 계산 ---
  final bankDiff = bankBalance - lastBankBalance;
  final stockDiff = stockBalance - lastStockBalance;
  final pensionDiff = pensionBalance - lastPensionBalance;

  final totalValuation = bankBalance + stockBalance + pensionBalance;
  final lastTotalValuation =
      lastBankBalance + lastStockBalance + lastPensionBalance;
  final diffFromLastMonth = totalValuation - lastTotalValuation;

  return DashboardSummary(
    yearMonth: selectedMonth,
    totalInvested: totalInvested,
    bankBalance: bankBalance,
    stockBalance: stockBalance,
    pensionBalance: pensionBalance,
    diffFromLastMonth: diffFromLastMonth,
    bankDiffFromLastMonth: bankDiff,
    stockDiffFromLastMonth: stockDiff,
    pensionDiffFromLastMonth: pensionDiff,
  );
}
