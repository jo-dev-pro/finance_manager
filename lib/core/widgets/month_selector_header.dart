// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../utils/responsive_extension.dart';
// import 'desktop/desktop_monthly_selector_header.dart';
// import 'mobile/mobile_monthly_selector_header.dart';

// // 날짜 목록 선택 - 공통
// class MonthSelectorHeader extends ConsumerWidget {
//   final List<String> months;
//   final String currentMonth;

//   const MonthSelectorHeader({
//     super.key,
//     required this.months,
//     required this.currentMonth,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     if (context.isMobile) {
//       return MobileMonthSelectorHeader(
//         months: months,
//         currentMonth: currentMonth,
//       );
//     }

//     return DesktopMonthSelectorHeader(
//       months: months,
//       currentMonth: currentMonth,
//     );
//   }
// }