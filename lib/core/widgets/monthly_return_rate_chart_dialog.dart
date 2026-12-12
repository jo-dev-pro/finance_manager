// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../utils/responsive_extension.dart';
// import 'desktop/desktop_mobile_monthly_return_rate_chart_dialog.dart';
// import 'mobile/mobile_monthly_return_rate_chart_dialog.dart';

// typedef MonthlyReturnRateCalculator = double Function(
//   WidgetRef ref,
//   String yearMonth,
// );

// class MonthlyReturnRateChartDialog extends ConsumerWidget {
//   final String titleText;
//   final String accountName;
//   final String? logoUrl;
//   final MonthlyReturnRateCalculator rateCalculator;
//   final String emptyMessage;
//   final bool showAccountLogoInTitleRow;

//   const MonthlyReturnRateChartDialog({
//     super.key,
//     required this.titleText,
//     required this.accountName,
//     required this.logoUrl,
//     required this.rateCalculator,
//     this.emptyMessage = '표시할 월별 수익률 데이터가 없습니다.',
//     this.showAccountLogoInTitleRow = false,
//   });

//   static Future<void> show(
//     BuildContext context, {
//     required String titleText,
//     required String accountName,
//     required String? logoUrl,
//     required MonthlyReturnRateCalculator rateCalculator,
//     String emptyMessage = '표시할 월별 수익률 데이터가 없습니다.',
//     bool showAccountLogoInTitleRow = false,
//   }) {
//     return showDialog<void>(
//       context: context,
//       builder:
//           (_) => MonthlyReturnRateChartDialog(
//             titleText: titleText,
//             accountName: accountName,
//             logoUrl: logoUrl,
//             rateCalculator: rateCalculator,
//             emptyMessage: emptyMessage,
//             showAccountLogoInTitleRow: showAccountLogoInTitleRow,
//           ),
//     );
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     if (context.isMobile) {
//       return MobileMonthlyReturnRateChartDialog(
//         titleText: titleText,
//         accountName: accountName,
//         logoUrl: logoUrl,
//         rateCalculator: rateCalculator,
//         emptyMessage: emptyMessage,
//         showAccountLogoInTitleRow: showAccountLogoInTitleRow,
//       );
//     }

//     return DesktopMonthlyReturnRateChartDialog(
//       titleText: titleText,
//       accountName: accountName,
//       logoUrl: logoUrl,
//       rateCalculator: rateCalculator,
//       emptyMessage: emptyMessage,
//       showAccountLogoInTitleRow: showAccountLogoInTitleRow,
//     );
//   }
// }