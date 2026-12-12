import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router_path.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/desktop/desktop_main_appbar.dart';
import '../../../../core/widgets/main_constrainedbox.dart';

class DesktopAllMenuScreen extends StatelessWidget {
  final bool isSyncingStockBalances;
  final VoidCallback onSyncStockBalances;
  final VoidCallback onPrintMonthlyClosePrices;
  final VoidCallback onExportStockExcel;

  const DesktopAllMenuScreen({
    super.key,
    required this.isSyncingStockBalances,
    required this.onSyncStockBalances,
    required this.onPrintMonthlyClosePrices,
    required this.onExportStockExcel,
  });

  @override
  Widget build(BuildContext context) {
    final guideAndAccountItems = [
      _DesktopMenuItemData(
        icon: Icons.help_outline,
        title: '자산 관리 가이드',
        subtitle: '앱 사용법 및 자산 관리 기준 안내',
        onTap: () => context.push(AppRoutePath.assetsGuide),
      ),
      _DesktopMenuItemData(
        icon: Icons.monetization_on_outlined,
        title: '투자금 관리',
        subtitle: '투자 원금 및 자금 내역 관리',
        onTap: () => context.push(AppRoutePath.investment),
      ),
      _DesktopMenuItemData(
        icon: Icons.account_balance_outlined,
        title: '계좌 관리',
        subtitle: '은행·증권·연금 계좌 등록 및 상태 관리',
        onTap: () => context.push(AppRoutePath.account),
      ),
      _DesktopMenuItemData(
        icon: Icons.badge_outlined,
        title: '계좌명 관리',
        subtitle: '계좌 별칭 및 구분 명칭 관리',
        onTap: () => context.push(AppRoutePath.accountName),
      ),
    ];

    final stockItems = [
      _DesktopMenuItemData(
        icon: Icons.show_chart,
        title: '주식 종목명 관리',
        subtitle: '종목코드 및 종목명 마스터 관리',
        onTap: () => context.push(AppRoutePath.stockItem),
      ),
      _DesktopMenuItemData(
        icon: Icons.pie_chart_outline,
        title: '주식 계좌별 보유종목 관리',
        subtitle: '계좌에 편입된 보유 종목 설정',
        onTap: () => context.push(AppRoutePath.stockHoldingItem),
      ),
      _DesktopMenuItemData(
        icon: Icons.history,
        title: '해지 주식 종목 내역',
        subtitle: '전량 매도 및 해지된 주식 종목 손익 조회',
        onTap: () => context.go(AppRoutePath.terminatedStockItems),
      ),
    ];

    final pensionItems = [
      _DesktopMenuItemData(
        icon: Icons.savings_outlined,
        title: '연금 상품명 관리',
        subtitle: '연금 펀드·상품 마스터 관리',
        onTap: () => context.push(AppRoutePath.pensionProduct),
      ),
      _DesktopMenuItemData(
        icon: Icons.account_balance_wallet_outlined,
        title: '연금 계좌별 보유상품 관리',
        subtitle: '연금 계좌에 보유 중인 상품 설정',
        onTap: () => context.push(AppRoutePath.pensionAccountProduct),
      ),
      _DesktopMenuItemData(
        icon: Icons.history,
        title: '해지 연금 상품 내역',
        subtitle: '전액 환매 및 해지된 연금 상품 손익 조회',
        onTap: () => context.go(AppRoutePath.terminatedPensionProducts),
      ),
    ];

    final migrationItems = [
      _DesktopMenuItemData(
        icon: Icons.sync,
        title: '월말주식 평가액 동기화',
        subtitle:
            isSyncingStockBalances
                ? '동기화 진행 중...'
                : '월말주식 평가액과 기존 balance가 다른 항목만 골라 업데이트',
        onTap: isSyncingStockBalances ? () {} : onSyncStockBalances,
      ),
      _DesktopMenuItemData(
        icon: Icons.print_outlined,
        title: '월말주식 현재가',
        subtitle:
            isSyncingStockBalances
                ? '동기화 진행 중...'
                : '월말주식 현재가 프린트',
        onTap: isSyncingStockBalances ? () {} : onPrintMonthlyClosePrices,
      ),
      _DesktopMenuItemData(
        icon: Icons.table_view_outlined,
        title: '월말주식 DB 엑셀 내보내기',
        subtitle: '계좌별·종목별 월말 전체 데이터를 엑셀(.xlsx)로 저장',
        onTap: onExportStockExcel,
      ),
    ];

    return Scaffold(
      appBar: const DesktopMainAppBar(titleText: '전체 메뉴'),
      body: MainConstrainedBox(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '전체 관리 메뉴',
                      style: AppTextStyles.titleMedium(
                        context,
                        color: Colors.indigo.shade900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '가이드·계좌 · 주식·연금·도구',
                      style: AppTextStyles.caption(
                        context,
                        color: Colors.indigo.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _DesktopMenuSectionCard(
                          sectionTitle: '가이드 · 자금 · 계좌 설정',
                          items: guideAndAccountItems,
                        ),
                        const SizedBox(height: 16),
                        _DesktopMenuSectionCard(
                          sectionTitle: '연금 관리',
                          items: pensionItems,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        _DesktopMenuSectionCard(
                          sectionTitle: '주식 관리',
                          items: stockItems,
                        ),
                        const SizedBox(height: 16),
                        _DesktopMenuSectionCard(
                          sectionTitle: '마이그레이션 & 내보내기',
                          items: migrationItems,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopMenuItemData {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DesktopMenuItemData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _DesktopMenuSectionCard extends StatelessWidget {
  final String sectionTitle;
  final List<_DesktopMenuItemData> items;

  const _DesktopMenuSectionCard({
    required this.sectionTitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Text(
              sectionTitle,
              style: AppTextStyles.caption(
                context,
                color: Colors.indigo.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Divider(height: 1, color: Colors.indigo.shade100),
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 62,
                endIndent: 18,
                color: Colors.indigo.shade50,
              ),
            _DesktopMenuTile(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _DesktopMenuTile extends StatelessWidget {
  final _DesktopMenuItemData item;

  const _DesktopMenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.indigo.shade100),
              ),
              child: Icon(
                item.icon,
                color: Colors.indigo.shade700,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppTextStyles.titleMedium(
                      context,
                      color: Colors.indigo.shade900,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: AppTextStyles.caption(
                      context,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.indigo.shade300,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}