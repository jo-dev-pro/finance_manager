// import 'package:flutter/material.dart';

// import '../utils/responsive_extension.dart';
// import 'desktop/desktop_monthly_evaluation_summary_card.dart';
// import 'mobile/mobile_monthly_evaluation_summary_card.dart';

// // 주식,연금 평가요약 카드
// class EvaluationMetric {
//   final String label;
//   final String value;

//   const EvaluationMetric({required this.label, required this.value});
// }

// class MonthlyEvaluationSummaryCard extends StatelessWidget {
//   final String title;
//   final String? badgeText;
//   final String totalBalanceText;
//   final String principalText;

//   final num? profitLoss;
//   final num? profitRate;
//   final num? diffFromLastMonth;
//   final bool isForeign;

//   final List<EvaluationMetric> detailMetrics;

//   const MonthlyEvaluationSummaryCard({
//     super.key,
//     required this.title,
//     this.badgeText,
//     required this.totalBalanceText,
//     required this.principalText,
//     this.profitLoss,
//     this.profitRate,
//     this.diffFromLastMonth,
//     this.isForeign = false,
//     this.detailMetrics = const [],
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (context.isMobile) {
//       return MobileMonthlyEvaluationSummaryCard(
//         title: title,
//         badgeText: badgeText,
//         totalBalanceText: totalBalanceText,
//         principalText: principalText,
//         profitLoss: profitLoss,
//         profitRate: profitRate,
//         diffFromLastMonth: diffFromLastMonth,
//         isForeign: isForeign,
//         detailMetrics: detailMetrics,
//       );
//     }

//     return DesktopMonthlyEvaluationSummaryCard(
//       title: title,
//       badgeText: badgeText,
//       totalBalanceText: totalBalanceText,
//       principalText: principalText,
//       profitLoss: profitLoss,
//       profitRate: profitRate,
//       diffFromLastMonth: diffFromLastMonth,
//       isForeign: isForeign,
//       detailMetrics: detailMetrics,
//     );
//   }
// }