import 'package:collection/collection.dart'; // firstWhereOrNull 확장 메서드 사용
import 'package:flutter/material.dart'; // Flutter 기본 UI 위젯

import '../../../../core/utils/app_text_styles.dart'; // 앱 공용 텍스트 스타일
import '../../../../core/utils/number_formatter.dart'; // 통화 및 부호 포맷터
import '../../../../core/widgets/jcomment.dart'; // 주석 표시 위젯
import '../../../../core/widgets/jtext.dart'; // JText 위젯
import '../../../../core/widgets/main_constrainedbox.dart'; // 최대 폭 제한 컨테이너
import '../../../../core/widgets/mobile/mobile_appbar.dart'; // 모바일 앱바
import '../../../../core/widgets/mobile/mobile_monthly_account_seletor_header.dart'; // 월/계좌 선택 헤더
import '../../../../core/widgets/mobile/mobile_monthly_evaluation_summary_card.dart'; // 월말평가 요약 카드
import '../../../../core/widgets/mobile/mobile_monthly_return_rate_chart_dialog.dart'; // 수익률 차트 다이얼로그
import '../../../../core/widgets/mobile/mobile_section_title.dart'; // 모바일 섹션 제목
import '../../../../models/account/account.dart'; // 계좌 모델
import '../../../../models/account/account_name.dart'; // 계좌명 모델
import '../../../../models/stock/monthly_stock_account_balance.dart'; // 주식 계좌 월말 잔고 모델
import '../../../../models/stock/monthly_stock_balance.dart'; // 주식 종목 월말 잔고 모델
import '../../../../models/stock/stock_item.dart'; // 주식 종목 마스터 모델
import '../../../../providers/stock/monthly_stock_balance_provider.dart'; // 주식 잔고 프로바이더

// 모바일 주식 월말평가 화면
class MobileMonthlyStockSummaryScreen extends StatelessWidget {
  final List<String> months; // 선택 가능 기준월 목록
  final String currentMonth; // 현재 선택된 기준월
  final String? selectedAccountValue; // 선택된 계좌 필터 값
  final List<MobileMonthAccountSelectorItem> accountFilterItems; // 계좌 필터 항목
  final String? exchangeBadgeText; // 환율 배지 텍스트
  final String totalBalanceDisplayText; // 총 평가액 표시 문자열
  final double totalPrincipal; // 총 원금
  final double totalProfit; // 총 손익
  final double totalReturnRate; // 총 수익률
  final double totalCashBalance; // 총 현금잔액
  final double totalPayout; // 누적 배당 합계
  final double totalCumulativeWithdrawal; // 누적 인출 합계
  final double summaryDiffFromLastMonth; // 전월 대비 요약 증감
  final List<Account> stockAccounts; // 증권 계좌 목록
  final Map<String?, AccountName> accountNameMap; // 계좌명 맵
  final Map<String, MonthlyStockAccountBalance> accountBalanceMap; // 계좌별 잔고 맵
  final Map<String, Account> accountMap; // 계좌 맵
  final Map<String, StockItem> stockItemMap; // 종목 마스터 맵
  final List<MonthlyStockBalance> filteredStockItems; // 필터링된 당월 종목 내역
  final List<MonthlyStockBalance> lastItems; // 전월 종목 내역
  final ValueChanged<String> onMonthChanged; // 기준월 변경 콜백
  final ValueChanged<String?> onAccountChanged; // 계좌 변경 콜백

  const MobileMonthlyStockSummaryScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.selectedAccountValue,
    required this.accountFilterItems,
    required this.exchangeBadgeText,
    required this.totalBalanceDisplayText,
    required this.totalPrincipal,
    required this.totalProfit,
    required this.totalReturnRate,
    required this.totalCashBalance,
    required this.totalPayout,
    required this.totalCumulativeWithdrawal,
    required this.summaryDiffFromLastMonth,
    required this.stockAccounts,
    required this.accountNameMap,
    required this.accountBalanceMap,
    required this.accountMap,
    required this.stockItemMap,
    required this.filteredStockItems,
    required this.lastItems,
    required this.onMonthChanged,
    required this.onAccountChanged,
  });

  // 계좌 로고와 계좌명을 함께 렌더링
  Widget _buildAccountLogoAndName({
    required BuildContext context,
    required String? logoUrl,
    required String accountName,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (logoUrl != null && logoUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              logoUrl,
              width: 18,
              height: 18,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Icon(
                    Icons.account_balance,
                    size: 15,
                    color: Colors.grey.shade600,
                  ),
            ),
          )
        else
          Icon(Icons.account_balance, size: 15, color: Colors.grey.shade600),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(titleText: '주식 월말평가'),
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MobileMonthAccountSelectorHeader(
                months: months,
                currentMonth: currentMonth,
                onMonthChanged: onMonthChanged,
                selectedAccountValue: selectedAccountValue,
                accountItems: accountFilterItems,
                onAccountChanged: onAccountChanged,
              ),
              const SizedBox(height: 16),
              MobileMonthlyEvaluationSummaryCard(
                title: '평가액(현금포함)',
                badgeText: exchangeBadgeText,
                totalBalanceText: totalBalanceDisplayText,
                principalText: totalPrincipal.toCurrency(isForeign: false),
                profitLoss: totalProfit,
                profitRate: totalReturnRate,
                detailMetrics: [
                  MobileEvaluationMetric(
                    label: '현금잔액',
                    value: totalCashBalance.toCurrency(isForeign: false),
                  ),
                  MobileEvaluationMetric(
                    label: '누적 배당',
                    value: totalPayout.toCurrency(isForeign: false),
                  ),
                  MobileEvaluationMetric(
                    label: '누적 인출',
                    value: totalCumulativeWithdrawal.toCurrency(
                      isForeign: false,
                    ),
                  ),
                ],
                diffFromLastMonth: summaryDiffFromLastMonth,
              ),
              JComment(
                '※ 지니 계좌는 제외',
                style: AppTextStyles.caption(
                  context,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('보유 종목별 월말 내역'),
              if (filteredStockItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      '$currentMonth에 등록된 주식 월말 데이터가 없습니다.',
                      style: AppTextStyles.body(context, color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredStockItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredStockItems[index]; // 종목 잔고
                    final matchedAcc = accountMap[item.accountId]; // 매칭 계좌
                    final nameObj =
                        matchedAcc != null
                            ? accountNameMap[matchedAcc.accountNameId]
                            : null; // 계좌명 객체
                    final accountName = nameObj?.accountName ?? '주식계좌'; // 표시 계좌명
                    final isForeign = matchedAcc?.isForeignCurrency ?? false; // 외화 여부

                    final stock = stockItemMap[item.stockItemId]; // 종목 마스터
                    final stockNameOnly = stock?.itemName ?? '알 수 없는 종목'; // 종목명
                    final stockCode = stock?.stockCode ?? ''; // 종목코드
                    final displayName =
                        stockCode.isNotEmpty
                            ? '$stockNameOnly ($stockCode)'
                            : stockNameOnly; // 카드 제목

                    final itemBalance = item.quantity * item.currentPrice; // 종목 평가액
                    final avgPrice = item.averagePurchasePrice; // 평단가

                    final lastItem = lastItems.firstWhereOrNull(
                      (prev) =>
                          prev.accountId == item.accountId &&
                          prev.stockItemId == item.stockItemId,
                    ); // 전월 동일 종목 잔고
                    final lastBalance =
                        lastItem != null
                            ? lastItem.quantity * lastItem.currentPrice
                            : 0.0; // 전월 평가액
                    final diffFromLastMonth = itemBalance - lastBalance; // 전월 대비 증감
                    final itemProfit =
                        (itemBalance +
                            item.totalPayout +
                            item.totalWithdrawal) -
                        item.principal; // 누적 손익
                    final itemReturnRate =
                        item.principal > 0
                            ? (itemProfit / item.principal) * 100
                            : 0.0; // 누적 수익률

                    return Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap:
                            () => MobileMonthlyReturnRateChartDialog.show(
                              context,
                              titleText: '$displayName 월별 수익률 (%)',
                              accountName: accountName,
                              logoUrl: matchedAcc?.logoUrl,
                              rateCalculator: (dialogRef, ym) {
                                final monthItems =
                                    dialogRef
                                        .watch(monthlyStockBalanceProvider(ym))
                                        .value ??
                                    [];
                                final matchedItems = monthItems.where(
                                  (prev) =>
                                      prev.accountId == item.accountId &&
                                      prev.stockItemId == item.stockItemId,
                                );
                                final totalBal = matchedItems.fold<double>(
                                  0.0,
                                  (sum, prev) =>
                                      sum + (prev.quantity * prev.currentPrice),
                                );
                                final totalPayout = matchedItems.fold<double>(
                                  0.0,
                                  (sum, prev) => sum + prev.totalPayout,
                                );
                                final totalWithdrawal = matchedItems
                                    .fold<double>(
                                      0.0,
                                      (sum, prev) => sum + prev.totalWithdrawal,
                                    );
                                final totalPrin = matchedItems.fold<double>(
                                  0.0,
                                  (sum, prev) => sum + prev.principal,
                                );
                                if (totalPrin <= 0) return 0.0;
                                final profit =
                                    (totalBal + totalPayout + totalWithdrawal) -
                                    totalPrin;
                                return (profit / totalPrin) * 100;
                              },
                            ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: AppTextStyles.titleMedium(
                                  context,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildAccountLogoAndName(
                                context: context,
                                logoUrl: matchedAcc?.logoUrl,
                                accountName: accountName,
                              ),
                              const SizedBox(height: 4),
                              JText(
                                '수량: ${item.quantity.toCommaString()} · 평단가: ${avgPrice.toCurrency(isForeign: isForeign)} · 현재가: ${item.currentPrice.toCurrency(isForeign: isForeign)}',
                                role: JTextRole.caption,
                                style: AppTextStyles.caption(
                                  context,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const Divider(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '평가액',
                                    style: AppTextStyles.body(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  JText(
                                    itemBalance.toCurrency(
                                      isForeign: isForeign,
                                    ),
                                    role: JTextRole.number,
                                    style: AppTextStyles.number(
                                      context,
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
                                    '원금',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  JText(
                                    item.principal.toCurrency(
                                      isForeign: isForeign,
                                    ),
                                    role: JTextRole.number,
                                    style: AppTextStyles.number(
                                      context,
                                      color: Colors.grey.shade700,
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
                                    '손익',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      JText(
                                        itemProfit.toSignedCurrency(
                                          isForeign: isForeign,
                                        ),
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
                              const SizedBox(height: 6),
                              JText(
                                '당월 인출: ${item.monthlyWithdrawal.toCurrency(isForeign: isForeign)}',
                                role: JTextRole.caption,
                                style: AppTextStyles.caption(
                                  context,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              JText(
                                '누적 인출: ${item.totalWithdrawal.toCurrency(isForeign: isForeign)}',
                                role: JTextRole.caption,
                                style: AppTextStyles.caption(
                                  context,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    JText(
                                      '당월 배당: ${item.monthlyPayout.toCurrency(isForeign: isForeign)}',
                                      role: JTextRole.caption,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.teal.shade700,
                                      ),
                                    ),
                                    JText(
                                      '누적 배당: ${item.totalPayout.toCurrency(isForeign: isForeign)}',
                                      role: JTextRole.caption,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: Colors.teal.shade900,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 16, color: Colors.black12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '전월 대비: ',
                                    style: AppTextStyles.caption(
                                      context,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  JText(
                                    diffFromLastMonth.toSignedCurrency(
                                      isForeign: isForeign,
                                    ),
                                    role: JTextRole.number,
                                    signedValue: diffFromLastMonth,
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
      ),
    );
  }
}