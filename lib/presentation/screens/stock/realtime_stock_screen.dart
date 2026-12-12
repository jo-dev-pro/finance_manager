import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/utils/toss_direct_api_service.dart';
import '../../../../core/utils/upbit_api_service.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/desktop/desktop_monthly_account_seletor_header.dart';
import '../../../../core/widgets/mobile/mobile_monthly_account_seletor_header.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_account_balance_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';
import 'responsive_screens/desktop_realtime_stock_screen.dart';
import 'responsive_screens/mobile_realtime_stock_screen.dart';

class RealtimeStockScreen extends ConsumerStatefulWidget {
  const RealtimeStockScreen({super.key});

  @override
  ConsumerState<RealtimeStockScreen> createState() =>
      _RealtimeAssetScreenState();
}

class _RealtimeAssetScreenState extends ConsumerState<RealtimeStockScreen> {
  static const String _excludedAccountName = '지니';

  String? _selectedAccountId;
  bool _isLoadingQuotes = false;
  DateTime? _lastUpdatedAt;
  DateTime? _exchangeRateDate;

  Map<String, RealtimeQuote> _quoteMap = {};
  double _realtimeExchangeRate = 1380.0;

  String _getPreviousYearMonth(DateTime referenceDate) {
    final prevMonthDate = DateTime(
      referenceDate.year,
      referenceDate.month - 1,
      1,
    );
    return DateFormat('yyyy-MM').format(prevMonthDate);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshRealtimeQuotes();
    });
  }

  Future<void> _refreshRealtimeQuotes() async {
    if (_isLoadingQuotes) return;
    setState(() => _isLoadingQuotes = true);

    try {
      final months = ref.read(availableYearMonthsProvider).value ?? [];
      if (months.isEmpty) return;

      final latestMonth = months.first;
      final stockBalances =
          ref.read(monthlyStockBalanceProvider(latestMonth)).value ?? [];
      final stockItems = ref.read(stockItemProvider).value ?? [];
      final stockItemMap = {for (var s in stockItems) s.id!: s};

      final List<String> tossCodes = [];
      final List<String> upbitMarkets = [];

      for (var b in stockBalances) {
        if (b.quantity <= 0) continue;
        final item = stockItemMap[b.stockItemId];
        final code = item?.stockCode.trim() ?? '';
        if (code.isEmpty) continue;

        if (code.startsWith('KRW-') || code.startsWith('USDT-')) {
          upbitMarkets.add(code);
        } else {
          tossCodes.add(code);
        }
      }

      final Map<String, RealtimeQuote> fetchedQuotes = {};

      if (upbitMarkets.isNotEmpty) {
        final upbitResult = await UpbitApiService.getRealtimeQuotes(
          upbitMarkets.toSet().toList(),
        );
        fetchedQuotes.addAll(upbitResult);
      }

      final rateFuture = TossDirectApiService.getCurrentExchangeRate();
      final tossResult = await TossDirectApiService.getRealtimeQuotes(
        tossCodes.toSet().toList(),
      );
      fetchedQuotes.addAll(tossResult);

      final fetchedRate = await rateFuture;
      final now = DateTime.now();

      if (mounted) {
        setState(() {
          _quoteMap = fetchedQuotes;
          if (fetchedRate != null && fetchedRate > 0) {
            _realtimeExchangeRate = fetchedRate;
            _exchangeRateDate = now;
          }
          _lastUpdatedAt = now;
        });
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.showError(context, '실시간 시세 조회 중 오류가 발생했습니다: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingQuotes = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableMonthsAsync = ref.watch(availableYearMonthsProvider);
    final accounts = ref.watch(accountProvider).value ?? [];
    final accountNames = ref.watch(accountNameProvider).value ?? [];
    final stockItems = ref.watch(stockItemProvider).value ?? [];

    final accountMap = {for (var a in accounts) a.id!: a};
    final accountNameMap = {for (var an in accountNames) an.id: an};
    final stockItemMap = {for (var s in stockItems) s.id!: s};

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
        .where((a) => a.accountType.trim() == '증권' && a.status == '활동')
        .toList();

    final isValidAccountId = _selectedAccountId == null ||
        stockAccounts.any((acc) => acc.id == _selectedAccountId);
    final currentAccountValue = isValidAccountId ? _selectedAccountId : null;

    final selectedAcc =
        currentAccountValue != null ? accountMap[currentAccountValue] : null;
    final isSingleOverseasAccount = selectedAcc?.isForeignCurrency ?? false;

    final formattedRate = _realtimeExchangeRate.toExchangeRateString();
    final quoteDate = _lastUpdatedAt ?? DateTime.now();
    final rateBaseDateStr = (_exchangeRateDate ?? quoteDate).toYmdDot();
    final prevMonthEndStr = _getPreviousYearMonth(quoteDate);
    final lastUpdatedText = _lastUpdatedAt != null
        ? DateFormat('HH:mm:ss').format(_lastUpdatedAt!)
        : null;

    return availableMonthsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        body: Center(
          child: Text(
            '데이터 로드 실패: $err',
            style: AppTextStyles.body(context, color: context.errorColor),
          ),
        ),
      ),
      data: (months) {
        if (months.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text(
                '기준 보유 수량 데이터가 없습니다.',
                style: AppTextStyles.body(context, color: Colors.grey),
              ),
            ),
          );
        }

        final baseMonth = months.first;
        final baseBalances =
            ref.watch(monthlyStockBalanceProvider(baseMonth)).value ?? [];
        final baseAccountBalances =
            ref.watch(monthlyStockAccountBalanceProvider(baseMonth)).value ??
                [];

        final prevMonthBalances =
            ref.watch(monthlyStockBalanceProvider(prevMonthEndStr)).value ??
                [];
        final prevMonthAccountBalances =
            ref.watch(monthlyStockAccountBalanceProvider(prevMonthEndStr)).value ??
                [];

        final prevMonthAccountBalanceMap = {
          for (var ab in prevMonthAccountBalances) ab.accountId: ab,
        };

        final filteredItems = baseBalances.where((b) {
          if (b.quantity <= 0) return false;
          if (currentAccountValue != null) {
            return b.accountId == currentAccountValue;
          }
          return !genieAccountIds.contains(b.accountId);
        }).toList();

        final filteredAccountBalances = currentAccountValue == null
            ? baseAccountBalances
                .where((ab) => !genieAccountIds.contains(ab.accountId))
                .toList()
            : baseAccountBalances
                .where((ab) => ab.accountId == currentAccountValue)
                .toList();

        final hasAnyLiveQuote = filteredItems.any((item) {
          final code = stockItemMap[item.stockItemId]?.stockCode.trim() ?? '';
          return code.isNotEmpty && _quoteMap[code] != null;
        });

        double totalRealtimeAsset = 0;
        double totalPrincipal = 0;
        double totalPayoutAndSale = 0;
        double totalDailyDiff = 0;
        double totalPrevMonthEndAsset = 0;
        double rawForeignEval = 0;

        for (var item in filteredItems) {
          final acc = accountMap[item.accountId];
          final isForeign = acc?.isForeignCurrency ?? false;
          final rate = isForeign ? _realtimeExchangeRate : 1.0;

          final prevAccBal = prevMonthAccountBalanceMap[item.accountId];
          final prevRate = isForeign
              ? ((prevAccBal != null && prevAccBal.exchangeRate > 0)
                  ? prevAccBal.exchangeRate
                  : _realtimeExchangeRate)
              : 1.0;

          final stock = stockItemMap[item.stockItemId];
          final code = stock?.stockCode.trim() ?? '';
          final quote = _quoteMap[code];

          final livePrice = quote?.currentPrice ?? item.currentPrice;
          final dailyChangeUnit = quote?.changePrice ?? 0.0;

          final prevMonthItem = prevMonthBalances.firstWhereOrNull(
            (prev) =>
                prev.accountId == item.accountId &&
                prev.stockItemId == item.stockItemId,
          );
          final prevMonthUnitPrice =
              prevMonthItem?.currentPrice ?? item.currentPrice;

          final liveEval = item.quantity * livePrice;
          final liveEvalKrw = liveEval * rate;
          final prevMonthEndEvalKrw =
              (item.quantity * prevMonthUnitPrice) * prevRate;
          final dailyDiffKrw = (item.quantity * dailyChangeUnit) * rate;

          totalRealtimeAsset += liveEvalKrw;
          totalPrevMonthEndAsset += prevMonthEndEvalKrw;
          totalDailyDiff += dailyDiffKrw;
          totalPrincipal += item.principal * rate;
          totalPayoutAndSale +=
              (item.totalPayout + item.totalWithdrawal) * rate;

          if (isSingleOverseasAccount) {
            rawForeignEval += liveEval;
          }
        }

        double totalCashKrw = 0;
        double totalPrevMonthEndCashKrw = 0;
        double rawForeignCash = 0;

        for (var ab in filteredAccountBalances) {
          final acc = accountMap[ab.accountId];
          final isForeign = acc?.isForeignCurrency ?? false;
          final rate = isForeign ? _realtimeExchangeRate : 1.0;
          totalCashKrw += ab.cashBalance * rate;

          final prevAb = prevMonthAccountBalanceMap[ab.accountId];
          final prevCash = prevAb?.cashBalance ?? ab.cashBalance;
          final prevRate = isForeign
              ? ((prevAb != null && prevAb.exchangeRate > 0)
                  ? prevAb.exchangeRate
                  : _realtimeExchangeRate)
              : 1.0;
          totalPrevMonthEndCashKrw += prevCash * prevRate;

          if (isSingleOverseasAccount) {
            rawForeignCash += ab.cashBalance;
          }
        }

        totalRealtimeAsset += totalCashKrw;
        totalPrevMonthEndAsset += totalPrevMonthEndCashKrw;

        final rawForeignGrandTotal = rawForeignEval + rawForeignCash;
        final totalAssetDisplayText = isSingleOverseasAccount
            ? '${totalRealtimeAsset.round().toWon()} (${rawForeignGrandTotal.toUSD()})'
            : totalRealtimeAsset.round().toWon();

        final totalProfit =
            (totalRealtimeAsset + totalPayoutAndSale) - totalPrincipal;
        final totalReturnRate =
            totalPrincipal > 0 ? (totalProfit / totalPrincipal) * 100 : 0.0;
        final monthlyDiff = totalRealtimeAsset - totalPrevMonthEndAsset;

        void onAccountChanged(String? val) =>
            setState(() => _selectedAccountId = val);

        if (context.isMobile) {
          final mobileAccountFilterItems = stockAccounts.map((acc) {
            final accId = acc.id ?? '';
            final accName =
                accountNameMap[acc.accountNameId]?.accountName ?? '계좌';
            return MobileMonthAccountSelectorItem(
              value: accId,
              label: accName,
              logoUrl: acc.logoUrl,
            );
          }).toList();

          return MobileRealtimeStockScreen(
            currentAccountValue: currentAccountValue,
            accountFilterItems: mobileAccountFilterItems,
            baseMonth: baseMonth,
            formattedRate: formattedRate,
            rateBaseDateStr: rateBaseDateStr,
            hasAnyLiveQuote: hasAnyLiveQuote,
            filteredItems: filteredItems,
            accountMap: accountMap,
            accountNameMap: accountNameMap,
            stockItemMap: stockItemMap,
            quoteMap: _quoteMap,
            prevMonthBalances: prevMonthBalances,
            totalAssetDisplayText: totalAssetDisplayText,
            totalPrincipal: totalPrincipal,
            totalProfit: totalProfit,
            totalReturnRate: totalReturnRate,
            totalDailyDiff: totalDailyDiff,
            monthlyDiff: monthlyDiff,
            lastUpdatedText: lastUpdatedText,
            isLoadingQuotes: _isLoadingQuotes,
            onRefresh: _refreshRealtimeQuotes,
            onAccountChanged: onAccountChanged,
          );
        }

        final desktopAccountFilterItems = stockAccounts.map((acc) {
          final accId = acc.id ?? '';
          final accName = accountNameMap[acc.accountNameId]?.accountName ?? '계좌';
          return DesktopMonthAccountSelectorItem(
            value: accId,
            label: accName,
            logoUrl: acc.logoUrl,
          );
        }).toList();

        return DesktopRealtimeStockScreen(
          currentAccountValue: currentAccountValue,
          accountFilterItems: desktopAccountFilterItems,
          baseMonth: baseMonth,
          formattedRate: formattedRate,
          rateBaseDateStr: rateBaseDateStr,
          hasAnyLiveQuote: hasAnyLiveQuote,
          filteredItems: filteredItems,
          accountMap: accountMap,
          accountNameMap: accountNameMap,
          stockItemMap: stockItemMap,
          quoteMap: _quoteMap,
          prevMonthBalances: prevMonthBalances,
          totalAssetDisplayText: totalAssetDisplayText,
          totalPrincipal: totalPrincipal,
          totalProfit: totalProfit,
          totalReturnRate: totalReturnRate,
          totalDailyDiff: totalDailyDiff,
          monthlyDiff: monthlyDiff,
          lastUpdatedText: lastUpdatedText,
          isLoadingQuotes: _isLoadingQuotes,
          onRefresh: _refreshRealtimeQuotes,
          onAccountChanged: onAccountChanged,
        );
      },
    );
  }
}