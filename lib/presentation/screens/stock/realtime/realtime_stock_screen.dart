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
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/month_account_selector_header.dart';
import '../../../../core/widgets/monthly_return_rate_chart_dialog.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_account_balance_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';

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

      // 1. 업비트 시세 일괄 조회
      if (upbitMarkets.isNotEmpty) {
        final upbitResult = await UpbitApiService.getRealtimeQuotes(
          upbitMarkets.toSet().toList(),
        );
        fetchedQuotes.addAll(upbitResult);
      }

      // 2. 환율 및 토스 주식 시세 일괄 조회
      final rateFuture = TossDirectApiService.getCurrentExchangeRate();

      // 앞서 만든 일괄 조회 메서드 활용 (실패 시 예외 발생 또는 빈 결과 반환)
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

  Widget _buildAccountLogo({required String? logoUrl, double size = 18}) {
    if (logoUrl != null && logoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          logoUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder:
              (_, __, ___) => Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  size: size - 4,
                  color: Colors.indigo.shade700,
                ),
              ),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        Icons.account_balance_wallet,
        size: size - 4,
        color: Colors.indigo.shade700,
      ),
    );
  }

  Widget _buildAccountLogoAndName({
    required BuildContext context,
    required String? logoUrl,
    required String accountName,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAccountLogo(logoUrl: logoUrl, size: 18),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            accountName,
            style: AppTextStyles.caption(
              context,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDbPriceFallbackBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Text(
        'DB 단가 적용 중',
        style: AppTextStyles.caption(
          context,
          fontWeight: FontWeight.bold,
          color: Colors.amber.shade900,
        ).copyWith(fontSize: 11),
      ),
    );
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

    final genieAccountIds =
        accounts
            .where(
              (a) =>
                  a.id != null &&
                  accountNameMap[a.accountNameId]?.accountName.trim() ==
                      _excludedAccountName,
            )
            .map((a) => a.id!)
            .toSet();

    final stockAccounts =
        accounts
            .where((a) => a.accountType.trim() == '증권' && a.status == '활동')
            .toList();

    final isValidAccountId =
        _selectedAccountId == null ||
        stockAccounts.any((acc) => acc.id == _selectedAccountId);
    final currentAccountValue = isValidAccountId ? _selectedAccountId : null;

    final accountFilterItems =
        stockAccounts.map((acc) {
          final accId = acc.id ?? '';
          final accName =
              accountNameMap[acc.accountNameId]?.accountName ?? '계좌';
          return MonthAccountSelectorItem(
            value: accId,
            label: accName,
            logoUrl: acc.logoUrl,
          );
        }).toList();

    final selectedAcc =
        currentAccountValue != null ? accountMap[currentAccountValue] : null;
    final isSingleOverseasAccount = selectedAcc?.isForeignCurrency ?? false;

    final formattedRate = _realtimeExchangeRate.toExchangeRateString();
    final quoteDate = _lastUpdatedAt ?? DateTime.now();
    final rateBaseDateStr = (_exchangeRateDate ?? quoteDate).toYmdDot();
    final prevMonthEndStr = _getPreviousYearMonth(quoteDate);
    final isMobile = context.isMobile;

    return Scaffold(
      appBar: MainAppBar(
        titleText: '실시간 주식현황',
        actions: [
          if (_lastUpdatedAt != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  DateFormat('HH:mm:ss').format(_lastUpdatedAt!),
                  style: AppTextStyles.caption(
                    context,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          IconButton(
            onPressed: _isLoadingQuotes ? null : _refreshRealtimeQuotes,
            icon:
                _isLoadingQuotes
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.refresh),
            tooltip: '새로고침',
          ),
        ],
      ),
      body: availableMonthsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text(
            '데이터 로드 실패: $err',
            style: AppTextStyles.body(context, color: Colors.red.shade600),
          ),
        ),
        data: (months) {
          if (months.isEmpty) {
            return Center(
              child: Text(
                '기준 보유 수량 데이터가 없습니다.',
                style: AppTextStyles.body(context, color: Colors.grey),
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
              ref
                  .watch(monthlyStockAccountBalanceProvider(prevMonthEndStr))
                  .value ??
              [];

          final prevMonthAccountBalanceMap = {
            for (var ab in prevMonthAccountBalances) ab.accountId: ab,
          };

          final filteredItems =
              baseBalances.where((b) {
                if (b.quantity <= 0) return false;
                if (currentAccountValue != null) {
                  return b.accountId == currentAccountValue;
                }
                return !genieAccountIds.contains(b.accountId);
              }).toList();

          final filteredAccountBalances =
              currentAccountValue == null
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
            final prevRate =
                isForeign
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
            final prevRate =
                isForeign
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
          final totalAssetDisplayText =
              isSingleOverseasAccount
                  ? '${totalRealtimeAsset.round().toWon()} (${rawForeignGrandTotal.toUSD()})'
                  : totalRealtimeAsset.round().toWon();

          final totalProfit =
              (totalRealtimeAsset + totalPayoutAndSale) - totalPrincipal;
          final totalReturnRate =
              totalPrincipal > 0 ? (totalProfit / totalPrincipal) * 100 : 0.0;
          final monthlyDiff = totalRealtimeAsset - totalPrevMonthEndAsset;

          return MainConstrainedBox(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MonthAccountSelectorHeader(
                    months: const [],
                    currentMonth: '',
                    onMonthChanged: (_) {},
                    selectedAccountValue: currentAccountValue,
                    accountItems: accountFilterItems,
                    onAccountChanged:
                        (val) => setState(() => _selectedAccountId = val),
                  ),
                  const SizedBox(height: 8),

                  isMobile
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '수량 기준월: $baseMonth',
                            style: AppTextStyles.caption(
                              context,
                              color: Colors.indigo.shade600,
                            ),
                          ),
                          Text(
                            '환율: $formattedRate원(기준일:$rateBaseDateStr)',
                            style: AppTextStyles.caption(
                              context,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade700,
                            ),
                          ),
                        ],
                      )
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '수량 기준월: $baseMonth',
                            style: AppTextStyles.caption(
                              context,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            '환율: $formattedRate원(기준일:$rateBaseDateStr)',
                            style: AppTextStyles.caption(
                              context,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade700,
                            ),
                          ),
                        ],
                      ),
                  if (currentAccountValue == null) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        '※ 지니 계좌는 제외',
                        style: AppTextStyles.caption(
                          context,
                          color: Colors.red.shade600,
                        ),
                      ),
                    ),
                  ],
                  if (!hasAnyLiveQuote && filteredItems.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildDbPriceFallbackBadge(context),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '실시간 시세를 불러오지 못해 DB 단가로 계산 중입니다.',
                            style: AppTextStyles.caption(
                              context,
                              color: Colors.amber.shade900,
                            ).copyWith(fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),

                  // 상단 실시간 요약 카드
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade600,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '실시간 평가액',
                          style: AppTextStyles.body(
                            context,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        JText(
                          totalAssetDisplayText,
                          role: JTextRole.number,
                          softWrap: false,
                          style: AppTextStyles.number(
                            context,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ).copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 12),

                        const Divider(color: Colors.white24, height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '총 투자 원금',
                              style: AppTextStyles.caption(
                                context,
                                color: Colors.white70,
                              ),
                            ),
                            JText(
                              totalPrincipal.round().toWon(),
                              role: JTextRole.number,
                              style: AppTextStyles.number(
                                context,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '실시간 손익',
                              style: AppTextStyles.caption(
                                context,
                                color: Colors.white70,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                JText(
                                  totalProfit.round().toSignedWon(),
                                  role: JTextRole.number,
                                  signedValue: totalProfit,
                                  style: AppTextStyles.number(
                                    context,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                JText(
                                  ' (${totalReturnRate.toSignedPercent()})',
                                  role: JTextRole.caption,
                                  signedValue: totalReturnRate,
                                  style: AppTextStyles.caption(
                                    context,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Divider(color: Colors.white24, height: 1),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              '전일대비: ',
                              style: AppTextStyles.caption(
                                context,
                                color: Colors.white70,
                              ),
                            ),
                            JText(
                              totalDailyDiff.round().toSignedWon(),
                              role: JTextRole.number,
                              signedValue: totalDailyDiff,
                              style: AppTextStyles.number(
                                context,
                                fontWeight: FontWeight.bold,
                              ).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              '전월(${baseMonth.split('-')[1]})대비: ',
                              style: AppTextStyles.caption(
                                context,
                                color: Colors.white70,
                              ),
                            ),
                            JText(
                              monthlyDiff.round().toSignedWon(),
                              role: JTextRole.number,
                              signedValue: monthlyDiff,
                              style: AppTextStyles.number(
                                context,
                              ).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  const SectionTitle('보유 종목 평가 내역'),

                  if (filteredItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          '선택한 조건에 해당하는 보유 종목이 없습니다.',
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        final acc = accountMap[item.accountId];
                        final accountName =
                            acc != null
                                ? (accountNameMap[acc.accountNameId]
                                        ?.accountName ??
                                    '계좌')
                                : '계좌';
                        final isForeign = acc?.isForeignCurrency ?? false;

                        final stock = stockItemMap[item.stockItemId];
                        final stockName = stock?.itemName ?? '알 수 없는 종목';
                        final stockCode = stock?.stockCode.trim() ?? '';
                        final displayName = stockName;

                        final quote =
                            stockCode.isNotEmpty ? _quoteMap[stockCode] : null;
                        final isUsingDbPrice = quote == null;

                        final livePrice =
                            quote?.currentPrice ?? item.currentPrice;

                        final prevMonthItem = prevMonthBalances
                            .firstWhereOrNull(
                              (prev) =>
                                  prev.accountId == item.accountId &&
                                  prev.stockItemId == item.stockItemId,
                            );
                        final prevMonthUnitPrice =
                            prevMonthItem?.currentPrice ?? item.currentPrice;

                        final liveBalance = item.quantity * livePrice;
                        final monthlyDiffItem =
                            (livePrice - prevMonthUnitPrice) * item.quantity;

                        final itemProfit =
                            (liveBalance +
                                item.totalPayout +
                                item.totalWithdrawal) -
                            item.principal;
                        final itemReturnRate =
                            item.principal > 0
                                ? (itemProfit / item.principal) * 100
                                : 0.0;

                        String fmtMoney(double val) =>
                            isForeign ? val.toUSD() : val.round().toWon();

                        String fmtSignedMoney(double val) =>
                            isForeign
                                ? '${val > 0 ? '+' : ''}${val.toUSD()}'
                                : val.round().toSignedWon();

                        return Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap:
                                () => MonthlyReturnRateChartDialog.show(
                                  context,
                                  titleText: '$displayName 수익률 (%)',
                                  accountName: accountName,
                                  logoUrl: acc?.logoUrl,
                                  emptyMessage: '표시할 수익률 데이터가 없습니다.',
                                  rateCalculator: (dialogRef, ym) {
                                    final monthsList =
                                        dialogRef
                                            .watch(availableYearMonthsProvider)
                                            .value ??
                                        [];
                                    final latestYm =
                                        monthsList.isNotEmpty
                                            ? monthsList.reversed.toList().last
                                            : null;
                                    final liveQuote =
                                        stockCode.isNotEmpty
                                            ? _quoteMap[stockCode]
                                            : null;

                                    final monthItems =
                                        dialogRef
                                            .watch(
                                              monthlyStockBalanceProvider(ym),
                                            )
                                            .value ??
                                        [];
                                    final matchedItems = monthItems.where(
                                      (b) =>
                                          b.accountId == item.accountId &&
                                          b.stockItemId == item.stockItemId,
                                    );
                                    final totalPrin = matchedItems.fold<double>(
                                      0.0,
                                      (sum, b) => sum + b.principal,
                                    );
                                    if (totalPrin <= 0) return 0.0;

                                    final totalPayout = matchedItems
                                        .fold<double>(
                                          0.0,
                                          (sum, b) => sum + b.totalPayout,
                                        );
                                    final totalWithdrawal = matchedItems
                                        .fold<double>(
                                          0.0,
                                          (sum, b) => sum + b.totalWithdrawal,
                                        );

                                    final evalBal =
                                        (ym == latestYm && liveQuote != null)
                                            ? matchedItems.fold<double>(
                                                  0.0,
                                                  (sum, b) => sum + b.quantity,
                                                ) *
                                                liveQuote.currentPrice
                                            : matchedItems.fold<double>(
                                              0.0,
                                              (sum, b) => sum + b.balance,
                                            );

                                    final profit =
                                        (evalBal +
                                            totalPayout +
                                            totalWithdrawal) -
                                        totalPrin;
                                    return (profit / totalPrin) * 100;
                                  },
                                ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          displayName,
                                          style: AppTextStyles.titleMedium(
                                            context,
                                            fontWeight: FontWeight.bold,
                                          ).copyWith(fontSize: 15),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isUsingDbPrice) ...[
                                        const SizedBox(width: 8),
                                        _buildDbPriceFallbackBadge(context),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 6),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildAccountLogoAndName(
                                        context: context,
                                        logoUrl: acc?.logoUrl,
                                        accountName: accountName,
                                      ),
                                      JText(
                                        '원금: ${fmtMoney(item.principal)}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(
                                    color: Colors.black12,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 12),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '평가액',
                                        style: AppTextStyles.body(
                                          context,
                                        ).copyWith(fontSize: 13),
                                      ),
                                      JText(
                                        fmtMoney(liveBalance),
                                        role: JTextRole.number,
                                        style: AppTextStyles.number(
                                          context,
                                          fontWeight: FontWeight.bold,
                                        ).copyWith(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '총 손익',
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          JText(
                                            fmtSignedMoney(itemProfit),
                                            role: JTextRole.number,
                                            signedValue: itemProfit,
                                            style: AppTextStyles.number(
                                              context,
                                              fontWeight: FontWeight.bold,
                                            ).copyWith(
                                              fontSize: isForeign ? 12 : 13,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          JText(
                                            ' (${itemReturnRate.toSignedPercent()})',
                                            role: JTextRole.caption,
                                            signedValue: itemReturnRate,
                                            style: AppTextStyles.caption(
                                              context,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(
                                    color: Colors.black12,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 12),

                                  Row(
                                    children: [
                                      JText(
                                        '현재가: ${fmtMoney(livePrice)}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      JText(
                                        '수량: ${item.quantity.toCommaString()}',
                                        role: JTextRole.caption,
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),

                                  Row(
                                    children: [
                                      Text(
                                        '전월대비: ',
                                        style: AppTextStyles.caption(
                                          context,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      JText(
                                        fmtSignedMoney(monthlyDiffItem),
                                        role: JTextRole.number,
                                        signedValue: monthlyDiffItem,
                                        style: AppTextStyles.number(
                                          context,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}