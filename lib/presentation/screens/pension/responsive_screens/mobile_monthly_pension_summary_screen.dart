import 'package:collection/collection.dart'; // firstWhereOrNull 확장 메서드 사용
import 'package:flutter/material.dart'; // Flutter 기본 UI 위젯

import '../../../../core/utils/app_text_styles.dart'; // 앱 공용 텍스트 스타일
import '../../../../core/utils/number_formatter.dart'; // 통화 및 부호 포맷터
import '../../../../core/widgets/jtext.dart'; // JText 위젯
import '../../../../core/widgets/main_constrainedbox.dart'; // 최대 폭 제한 컨테이너
import '../../../../core/widgets/mobile/mobile_appbar.dart'; // 모바일 앱바
import '../../../../core/widgets/mobile/mobile_month_account_selector_header.dart'; // 월/계좌 선택 헤더
import '../../../../core/widgets/mobile/mobile_monthly_evaluation_summary_card.dart'; // 월말평가 요약 카드
import '../../../../core/widgets/mobile/mobile_monthly_return_rate_chart_dialog.dart'; // 수익률 차트 다이얼로그
import '../../../../core/widgets/mobile/mobile_section_title.dart'; // 모바일 섹션 제목
import '../../../../models/account/account.dart'; // 계좌 모델
import '../../../../models/account/account_name.dart'; // 계좌명 모델
import '../../../../models/pension/monthly_pension_account_balance.dart'; // 연금 계좌 월말 잔고 모델
import '../../../../models/pension/monthly_pension_balance.dart'; // 연금 상품 월말 잔고 모델
import '../../../../providers/pension/monthly_pension_balance_provider.dart'; // 연금 잔고 프로바이더

// 모바일 연금 월말평가 화면
class MobileMonthlyPensionSummaryScreen extends StatelessWidget {
  final List<String> months; // 선택 가능 기준월 목록
  final String currentMonth; // 현재 선택된 기준월
  final String? selectedAccountValue; // 선택된 계좌 필터 값
  final List<MobileMonthAccountSelectorItem> accountFilterItems; // 계좌 필터 항목
  final List<Account> pensionAccounts; // 연금 계좌 목록
  final Map<String?, AccountName> accountNameMap; // 계좌명 맵
  final Map<String, MonthlyPensionAccountBalance> accountBalanceMap; // 계좌별 잔고 맵
  final Map<String, Account> accountMap; // 계좌 맵
  final Map<String, String> productMap; // 상품명 맵
  final List<MonthlyPensionBalance> filteredPensionItems; // 필터링된 당월 상품 내역
  final List<MonthlyPensionBalance> lastItems; // 전월 상품 내역
  final double grandTotalBalance; // 총 평가액
  final double totalPensionPrincipal; // 총 원금
  final double totalProfit; // 총 손익
  final double totalReturnRate; // 총 수익률
  final double totalCashBalance; // 총 현금잔액
  final double totalMonthlyWithdrawal; // 당월 인출 합계
  final double totalCumulativeWithdrawal; // 누적 인출 합계
  final double summaryDiffFromLastMonth; // 전월 대비 요약 증감
  final ValueChanged<String> onMonthChanged; // 기준월 변경 콜백
  final ValueChanged<String?> onAccountChanged; // 계좌 변경 콜백

  const MobileMonthlyPensionSummaryScreen({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.selectedAccountValue,
    required this.accountFilterItems,
    required this.pensionAccounts,
    required this.accountNameMap,
    required this.accountBalanceMap,
    required this.accountMap,
    required this.productMap,
    required this.filteredPensionItems,
    required this.lastItems,
    required this.grandTotalBalance,
    required this.totalPensionPrincipal,
    required this.totalProfit,
    required this.totalReturnRate,
    required this.totalCashBalance,
    required this.totalMonthlyWithdrawal,
    required this.totalCumulativeWithdrawal,
    required this.summaryDiffFromLastMonth,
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
              width: 16,
              height: 16,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Icon(
                    Icons.account_balance,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
            ),
          )
        else
          Icon(Icons.account_balance, size: 14, color: Colors.grey.shade600),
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
      appBar: const MobileAppBar(titleText: '연금 월말평가'),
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
                title: '연금 월말평가',
                totalBalanceText: grandTotalBalance.round().toWon(),
                principalText: totalPensionPrincipal.round().toWon(),
                profitLoss: totalProfit.round(),
                profitRate: totalReturnRate,
                detailMetrics: [
                  MobileEvaluationMetric(
                    label: '현금잔액',
                    value: totalCashBalance.round().toWon(),
                  ),
                  MobileEvaluationMetric(
                    label: '당월 인출',
                    value: totalMonthlyWithdrawal.round().toWon(),
                  ),
                  MobileEvaluationMetric(
                    label: '누적 인출',
                    value: totalCumulativeWithdrawal.round().toWon(),
                  ),
                ],
                diffFromLastMonth: summaryDiffFromLastMonth.round(),
              ),
              const SizedBox(height: 12),
              const MobileSectionTitle('보유 상품별 월말 내역'),
              if (filteredPensionItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      '$currentMonth에 등록된 연금 월말 데이터가 없습니다.',
                      style: AppTextStyles.body(context, color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredPensionItems.length,
                  itemBuilder: (context, index) {
                    final balanceItem = filteredPensionItems[index]; // 상품 잔고
                    final matchedAcc = accountMap[balanceItem.accountId]; // 매칭 계좌
                    final nameObj =
                        matchedAcc != null
                            ? accountNameMap[matchedAcc.accountNameId]
                            : null; // 계좌명 객체
                    final accountName = nameObj?.accountName ?? '연금계좌'; // 표시 계좌명
                    final String displayName =
                        productMap[balanceItem.productId] ?? '알 수 없는 상품'; // 표시 상품명
                    final lastBalanceItem = lastItems.firstWhereOrNull(
                      (item) =>
                          item.accountId == balanceItem.accountId &&
                          item.productId == balanceItem.productId,
                    ); // 전월 동일 상품 잔고
                    final lastBalance = lastBalanceItem?.balance ?? 0.0; // 전월 평가액
                    final diffFromLastMonth = balanceItem.balance - lastBalance; // 전월 대비 증감
                    final double profitLoss =
                        balanceItem.balance - balanceItem.principal; // 상품 손익(평가액 - 원금)
                    final double returnRate = balanceItem.returnRate; // 수익률
                    final double monthlySale = balanceItem.monthlySale; // 당월 매도액
                    final double totalSale = balanceItem.totalSale; // 누적 매도액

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
                                final allBalances =
                                    dialogRef
                                        .watch(
                                          allMonthlyPensionBalancesProvider,
                                        )
                                        .value ??
                                    [];
                                final matchedItems = allBalances.where(
                                  (b) =>
                                      b.balanceItem.yearMonth == ym &&
                                      b.balanceItem.accountId ==
                                          balanceItem.accountId &&
                                      b.balanceItem.productId ==
                                          balanceItem.productId,
                                );
                                final totalBal = matchedItems.fold<double>(
                                  0.0,
                                  (sum, item) => sum + item.balanceItem.balance,
                                );
                                final totalPrin = matchedItems.fold<double>(
                                  0.0,
                                  (sum, item) =>
                                      sum + item.balanceItem.principal,
                                );
                                if (totalPrin <= 0) return 0.0;
                                return ((totalBal - totalPrin) / totalPrin) *
                                    100;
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: _buildAccountLogoAndName(
                                      context: context,
                                      logoUrl: matchedAcc?.logoUrl,
                                      accountName: accountName,
                                    ),
                                  ),
                                  if (balanceItem.purchaseDate != null &&
                                      balanceItem.purchaseDate!.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          '매수일: ${balanceItem.purchaseDate}',
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.indigo.shade600,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          softWrap: false,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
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
                                    balanceItem.balance.toWon(),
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
                                    balanceItem.principal.toWon(),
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
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  JText(
                                    profitLoss.toSignedWon(),
                                    role: JTextRole.number,
                                    signedValue: profitLoss,
                                    style: AppTextStyles.number(
                                      context,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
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
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: JText(
                                          '당월 매도: ${monthlySale.toWon()}',
                                          role: JTextRole.caption,
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.teal.shade700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: JText(
                                          '누적 매도: ${totalSale.toWon()}',
                                          role: JTextRole.caption,
                                          style: AppTextStyles.caption(
                                            context,
                                            color: Colors.teal.shade900,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 16, color: Colors.black12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '수익률: ',
                                            style: AppTextStyles.caption(
                                              context,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                          JText(
                                            returnRate.toSignedPercent(),
                                            role: JTextRole.number,
                                            signedValue: returnRate,
                                            style: AppTextStyles.number(
                                              context,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          JText(
                                            '(연환산: ${balanceItem.annualizedReturnRate.toSignedPercent()})',
                                            role: JTextRole.caption,
                                            style: AppTextStyles.caption(
                                              context,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '전월 대비: ',
                                            style: AppTextStyles.caption(
                                              context,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                          JText(
                                            diffFromLastMonth.toSignedWon(),
                                            role: JTextRole.number,
                                            signedValue: diffFromLastMonth,
                                            style: AppTextStyles.number(
                                              context,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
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
