import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_main_appbar.dart';

class MobileAssetManagementGuideScreen extends StatelessWidget {
  const MobileAssetManagementGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabLabelStyle = AppTextStyles.caption(
      context,
      fontWeight: FontWeight.bold,
    ).copyWith(fontSize: 12);

    final activeColor = context.primaryColor;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: MobileMainAppBar(
          titleText: '자산 관리 앱 사용 가이드',
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: TabBar(
              isScrollable: false,
              dividerColor: Colors.transparent,
              indicatorColor: activeColor,
              labelColor: activeColor,
              unselectedLabelColor: Colors.grey,
              labelPadding: const EdgeInsets.symmetric(horizontal: 8),
              labelStyle: tabLabelStyle,
              unselectedLabelStyle: tabLabelStyle.copyWith(
                fontWeight: FontWeight.normal,
              ),
              tabs: const [
                Tab(
                  iconMargin: EdgeInsets.only(bottom: 2),
                  icon: Icon(Icons.info_outline, size: 18),
                  text: 'DB규칙',
                ),
                Tab(
                  iconMargin: EdgeInsets.only(bottom: 2),
                  icon: Icon(Icons.account_balance, size: 18),
                  text: '은행',
                ),
                Tab(
                  iconMargin: EdgeInsets.only(bottom: 2),
                  icon: Icon(Icons.show_chart, size: 18),
                  text: '증권',
                ),
                Tab(
                  iconMargin: EdgeInsets.only(bottom: 2),
                  icon: Icon(Icons.savings, size: 18),
                  text: '연금',
                ),
              ],
            ),
          ),
        ),
        body: const MainConstrainedBox(
          child: TabBarView(
            children: [
              _MobileOverviewGuideTab(),
              _MobileBankGuideTab(),
              _MobileStockGuideTab(),
              _MobilePensionGuideTab(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileOverviewGuideTab extends StatelessWidget {
  const _MobileOverviewGuideTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 16),
        _buildMobileSectionCard(
          context: context,
          title: '📌 자산 관리 시스템 개요',
          color: context.primaryColor,
          child: Text(
            '본 앱은 은행(현금), 연금, 주식 3가지 자산 영역을 매월 말 스냅샷(기준년월) 기반으로 추적하고 관리합니다.\n\n'
            '동일한 달에 데이터를 다시 저장하더라도 덮어쓰기(Merge) 방식으로 최신 상태가 유지되며, 전월 데이터를 자동으로 불러와 편리하게 입력·수정할 수 있습니다.',
            style: AppTextStyles.body(context).copyWith(height: 1.55),
          ),
        ),
        const SizedBox(height: 16),
        _buildMobileSectionCard(
          context: context,
          title: '🗂️ Firestore DB 컬렉션 및 ID 규칙',
          color: Colors.indigo,
          child: Column(
            children: const [
              _MobileRuleItem(
                domain: '은행 계좌 월말',
                collection: 'monthly_bank_balance',
                rule: 'YYYY-MM_계정ID',
                desc: '계좌별 월말 현금 잔액 저장',
                accentColor: Colors.indigo,
              ),
              Divider(height: 16),
              _MobileRuleItem(
                domain: '연금 계좌 요약',
                collection: 'monthly_pension_account_balance',
                rule: 'YYYY-MM_계정ID',
                desc: '계좌 공통 예수금 및 월 입금·인출액',
                accentColor: Colors.indigo,
              ),
              Divider(height: 16),
              _MobileRuleItem(
                domain: '연금 상품별 월말',
                collection: 'monthly_pension_balance',
                rule: 'YYYY-MM_계정ID_상품ID',
                desc: '상품별 평가액, 원금, 매도·수령액',
                accentColor: Colors.indigo,
              ),
              Divider(height: 16),
              _MobileRuleItem(
                domain: '주식 계좌 요약',
                collection: 'monthly_stock_account_balance',
                rule: 'YYYY-MM_계정ID',
                desc: '주식 계좌별 월말 요약 현황 및 환율',
                accentColor: Colors.indigo,
              ),
              Divider(height: 16),
              _MobileRuleItem(
                domain: '주식 종목별 월말',
                collection: 'monthly_stock_balance',
                rule: 'YYYY-MM_계정ID_종목ID',
                desc: '종목별 평가액, 수량, 배당 및 매도 내역',
                accentColor: Colors.indigo,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileBankGuideTab extends StatelessWidget {
  const _MobileBankGuideTab();

  @override
  Widget build(BuildContext context) {
    final accent = Colors.blue.shade700;

    return ListView(
      children: [
        const SizedBox(height: 16),
        _buildMobileSectionCard(
          context: context,
          title: '🏦 은행 계좌 관리 가이드',
          color: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MobileGuideStepItem(
                step: '1',
                title: '기준월 선택',
                content: '상단에서 작성하고자 하는 기준년월(예: 2026-11)을 선택하거나 확인합니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '2',
                title: '월말 잔액 입력',
                content: '보유한 입출금 통장, 예금, 적금 계좌의 해당 월말 최종 잔액을 입력합니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '3',
                title: '저장 및 갱신',
                content:
                    '저장 시 YYYY-MM_계정ID 문서 ID로 기록됩니다. 추후 금액 변경 시 기존 데이터를 불러와 수정한 뒤 저장하면 최신 상태로 갱신됩니다.',
                accentColor: accent,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileStockGuideTab extends StatelessWidget {
  const _MobileStockGuideTab();

  @override
  Widget build(BuildContext context) {
    final accent = Colors.red.shade800;

    return ListView(
      children: [
        const SizedBox(height: 16),
        _buildMobileSectionCard(
          context: context,
          title: '📈 주식 계좌 관리 가이드',
          color: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MobileGuideStepItem(
                step: '*',
                title: '월말자료 입력',
                content:
                    '주식의 월말자료 입력시 모든 입력필드에는 전월말의 데이터가 자동으로 불러와집니다. 따라서 전월말 자료를 기준으로 당월말 자료를 수정·입력하면 됩니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '1',
                title: '주식 계좌 요약 관리',
                content:
                    '계좌별 예수금, 원금, 입출금 및 외화 계좌 환율 정보를 관리합니다 (monthly_stock_account_balance).',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '2',
                title: '종목별 포트폴리오 관리',
                content:
                    '보유 종목별로 당월 평가액, 보유 수량, 현재가, 당월/누적 배당 및 매도 내역을 기록합니다 (monthly_stock_balance).',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '3',
                title: '월별 추이 및 평가 분석',
                content:
                    'YYYY-MM_계정ID_종목ID 기준으로 저장된 스냅샷을 통해 전월 대비 변동, 계좌별 비중, 월말 수익률 추이를 확인할 수 있습니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '4',
                title: '월말 자료 입력 및 실시간 시세',
                content:
                    '월말 자료를 입력시 종목별 종가는 토스API를 통해 가져오며, 정규장이 아닌 오픈마켓의 종가를 반영합니다. 실시간 시세는 현 시점의 현재가를 반영합니다.',
                accentColor: accent,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobilePensionGuideTab extends StatelessWidget {
  const _MobilePensionGuideTab();

  @override
  Widget build(BuildContext context) {
    final accent = Colors.teal.shade700;

    return ListView(
      children: [
        const SizedBox(height: 16),
        _buildMobileSectionCard(
          context: context,
          title: '🛡️ 연금 계좌 관리 가이드',
          color: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MobileGuideStepItem(
                step: '*',
                title: '월말자료 입력시 조회방법',
                content:
                    '- 연금지급 : 연금수령신청/조회 - 연금지급내역조회\n'
                    '- 환매조회 : 연금거래조회/취소 - 거래내역(거래구분 : 지급)\n'
                    '- 평가액조회 : 계좌관리 - 운용현황보고서(기준일 : 조회월말)\n'
                    '- 연금저축 : 평가액 : 펀드메인 - 내펀드수익률조회 - 펀드실질투자수익률\n   보고서(전월말만 조회가능) / 과거는 카톡 참조\n'
                    '   연금지급 : 계좌거래내역조회(연금저축 선택)',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '*',
                title: '월말자료 입력',
                content:
                    '연금의 월말자료 입력시 모든 입력필드에는 전월말의 데이터가 자동으로 불러와집니다. 따라서 전월말 자료를 기준으로 당월말 자료를 수정·입력하면 됩니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '1',
                title: '계좌 공통 현금성 자산 (예수금) 입력',
                content:
                    'IRP, 연금저축 계좌 상단의 현금성 자산 영역에서 계좌 내 예수금(현금성 잔액)과 당월 입금·인출액을 입력합니다. 입금.인출은 누적관리됩니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '2',
                title: '개별 투자 상품 평가액 입력',
                content:
                    '보유 중인 펀드·ETF 상품별로 당월 평가액(또는 보유 좌수/기준가), 당월 매수액·매도액을 입력합니다. 매수.매도는 누적관리됩니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '3',
                title: '현금성 자산 분리 관리',
                content:
                    '중복 집계를 막기 위해 계좌 공통 예수금은 계좌 요약 영역에서 관리하고, 개별 투자 상품 평가액과 합산해 총 연금 자산을 계산합니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '4',
                title: '월별 추이 및 평가 분석',
                content:
                    'YYYY-MM_계정ID_종목ID 기준으로 저장된 스냅샷을 통해 전월 대비 변동, 계좌별 비중, 월말 수익률 추이를 확인할 수 있습니다.',
                accentColor: accent,
              ),
              _MobileGuideStepItem(
                step: '5',
                title: 'IRP 연금지급 입력 방법',
                content:
                    'IRP 연금지급은 당월 매도 좌수,기준가는 거래내역상 전월분을 넣어야 합니다.(전월 환매신청 - 당월입금 - 연금지급)',
                accentColor: accent,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _buildMobileSectionCard({
  required BuildContext context,
  required String title,
  required Color color,
  required Widget child,
}) {
  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.titleMedium(
              context,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 18),
          child,
        ],
      ),
    ),
  );
}

class _MobileRuleItem extends StatelessWidget {
  final String domain;
  final String collection;
  final String rule;
  final String desc;
  final Color accentColor;

  const _MobileRuleItem({
    required this.domain,
    required this.collection,
    required this.rule,
    required this.desc,
    this.accentColor = Colors.indigo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            domain,
            style: AppTextStyles.body(
              context,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '• 컬렉션 ID : ',
                style: AppTextStyles.caption(
                  context,
                  color: Colors.grey.shade700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: accentColor.withValues(alpha: 0.2)),
                ),
                child: Text(
                  rule,
                  style: AppTextStyles.caption(
                    context,
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ).copyWith(fontSize: 11),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '• 컬렉션: $collection',
            style: AppTextStyles.caption(
              context,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '• 설명: $desc',
            style: AppTextStyles.caption(
              context,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileGuideStepItem extends StatelessWidget {
  final String step;
  final String title;
  final String content;
  final Color accentColor;

  const _MobileGuideStepItem({
    required this.step,
    required this.title,
    required this.content,
    this.accentColor = Colors.teal,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              step,
              style: AppTextStyles.caption(
                context,
                color: accentColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body(
                    context,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  content,
                  style: AppTextStyles.caption(
                    context,
                    color: Colors.grey.shade700,
                  ).copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}