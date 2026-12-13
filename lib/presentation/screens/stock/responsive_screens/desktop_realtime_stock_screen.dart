import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/toss_direct_api_service.dart';
import '../../../../core/widgets/desktop/desktop_appbar.dart';
import '../../../../core/widgets/desktop/desktop_monthly_account_seletor_header.dart';
import '../../../../core/widgets/desktop/desktop_monthly_return_rate_chart_dialog.dart';
import '../../../../core/widgets/desktop/desktop_section_title.dart';
import '../../../../core/widgets/jtext.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../models/account/account.dart';
import '../../../../models/account/account_name.dart';
import '../../../../models/monthly_data/monthly_stock_balance.dart';
import '../../../../models/stock/stock_item.dart';
import '../../../../providers/dashboard/dashboard_provider.dart';
import '../../../../providers/monthly_data/monthly_stock_balance_provider.dart';

class DesktopRealtimeStockScreen extends StatelessWidget {
  final String? currentAccountValue;
  final List<DesktopMonthAccountSelectorItem> accountFilterItems;
  final String baseMonth;
  final String formattedRate;
  final String rateBaseDateStr;
  final bool hasAnyLiveQuote;
  final List<MonthlyStockBalance> filteredItems;
  final Map<String, Account> accountMap;
  final Map<String?, AccountName> accountNameMap;
  final Map<String, StockItem> stockItemMap;
  final Map<String, RealtimeQuote> quoteMap;
  final List<MonthlyStockBalance> prevMonthBalances;
  final String totalAssetDisplayText;
  final double totalPrincipal;
  final double totalProfit;
  final double totalReturnRate;
  final double totalDailyDiff;
  final double monthlyDiff;
  final String? lastUpdatedText;
  final bool isLoadingQuotes;
  final VoidCallback onRefresh;
  final ValueChanged<String?> onAccountChanged;

  const DesktopRealtimeStockScreen({
    super.key,
    required this.currentAccountValue,
    required this.accountFilterItems,
    required this.baseMonth,
    required this.formattedRate,
    required this.rateBaseDateStr,
    required this.hasAnyLiveQuote,
    required this.filteredItems,
    required this.accountMap,
    required this.accountNameMap,
    required this.stockItemMap,
    required this.quoteMap,
    required this.prevMonthBalances,
    required this.totalAssetDisplayText,
    required this.totalPrincipal,
    required this.totalProfit,
    required this.totalReturnRate,
    required this.totalDailyDiff,
    required this.monthlyDiff,
    required this.lastUpdatedText,
    required this.isLoadingQuotes,
    required this.onRefresh,
    required this.onAccountChanged,
  });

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
              color: Colors.indigo.shade800,
              fontWeight: FontWeight.w600,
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DesktopAppBar(
        titleText: '실시간 주식현황',
        actions: [
          if (lastUpdatedText != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  lastUpdatedText!,
                  style: AppTextStyles.caption(
                    context,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          IconButton(
            onPressed: isLoadingQuotes ? null : onRefresh,
            icon:
                isLoadingQuotes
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
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: DesktopMonthAccountSelectorHeader(
                        months: const [],
                        currentMonth: '',
                        onMonthChanged: (_) {},
                        selectedAccountValue: currentAccountValue,
                        accountItems: accountFilterItems,
                        onAccountChanged: onAccountChanged,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '수량 기준월: $baseMonth · ${filteredItems.length}종목',
                          style: AppTextStyles.caption(
                            context,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '환율: $formattedRate원(기준일:$rateBaseDateStr)',
                          style: AppTextStyles.caption(
                            context,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo.shade900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const DesktopSectionTitle('실시간 자산 요약'),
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
                                style: AppTextStyles.titleLarge(
                                  context,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Divider(color: Colors.white24, height: 1),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                    ),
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
                                    style: AppTextStyles.number(context),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const DesktopSectionTitle('보유 종목 평가 내역'),
                        if (filteredItems.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.indigo.shade100),
                            ),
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
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredItems.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 10),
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
                                  stockCode.isNotEmpty
                                      ? quoteMap[stockCode]
                                      : null;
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
                                  prevMonthItem?.currentPrice ??
                                  item.currentPrice;

                              final liveBalance = item.quantity * livePrice;
                              final monthlyDiffItem =
                                  (livePrice - prevMonthUnitPrice) *
                                  item.quantity;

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

                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.indigo.shade100,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap:
                                      () => DesktopMonthlyReturnRateChartDialog.show(
                                        context,
                                        titleText: '$displayName 수익률 (%)',
                                        accountName: accountName,
                                        logoUrl: acc?.logoUrl,
                                        emptyMessage: '표시할 수익률 데이터가 없습니다.',
                                        rateCalculator: (dialogRef, ym) {
                                          final monthsList =
                                              dialogRef
                                                  .watch(
                                                    availableYearMonthsProvider,
                                                  )
                                                  .value ??
                                              [];
                                          final latestYm =
                                              monthsList.isNotEmpty
                                                  ? monthsList.reversed
                                                      .toList()
                                                      .last
                                                  : null;
                                          final liveQuote =
                                              stockCode.isNotEmpty
                                                  ? quoteMap[stockCode]
                                                  : null;

                                          final monthItems =
                                              dialogRef
                                                  .watch(
                                                    monthlyStockBalanceProvider(
                                                      ym,
                                                    ),
                                                  )
                                                  .value ??
                                              [];
                                          final matchedItems = monthItems.where(
                                            (b) =>
                                                b.accountId == item.accountId &&
                                                b.stockItemId ==
                                                    item.stockItemId,
                                          );
                                          final totalPrin = matchedItems
                                              .fold<double>(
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
                                                (sum, b) =>
                                                    sum + b.totalWithdrawal,
                                              );

                                          final evalBal =
                                              (ym == latestYm &&
                                                      liveQuote != null)
                                                  ? matchedItems.fold<double>(
                                                        0.0,
                                                        (sum, b) =>
                                                            sum + b.quantity,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                displayName,
                                                style:
                                                    AppTextStyles.titleMedium(
                                                      context,
                                                      color:
                                                          Colors
                                                              .indigo
                                                              .shade900,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (isUsingDbPrice) ...[
                                              const SizedBox(width: 8),
                                              _buildDbPriceFallbackBadge(
                                                context,
                                              ),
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
                                        Divider(
                                          color: Colors.indigo.shade100,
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
                                                color: Colors.indigo.shade900,
                                              ),
                                            ),
                                            JText(
                                              fmtMoney(liveBalance),
                                              role: JTextRole.number,
                                              style: AppTextStyles.number(
                                                context,
                                                color: Colors.indigo.shade900,
                                                fontWeight: FontWeight.bold,
                                              ),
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
                                        Divider(
                                          color: Colors.indigo.shade100,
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
