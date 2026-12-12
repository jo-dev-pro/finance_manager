// import 'package:flutter/material.dart';

// import '../utils/app_text_styles.dart';
// import '../utils/responsive_extension.dart';
// import 'desktop/desktop_monthly_account_seletor_header.dart';
// import 'mobile/mobile_monthly_account_seletor_header.dart';

// // 계좌 목록 선택 - 공통
// class MonthAccountSelectorItem {
//   final String? value;
//   final String label;
//   final String? logoUrl;
//   final bool isBold;

//   const MonthAccountSelectorItem({
//     required this.value,
//     required this.label,
//     this.logoUrl,
//     this.isBold = false,
//   });
// }

// class MonthAccountSelectorHeader extends StatelessWidget {
//   final List<String> months;
//   final String currentMonth;
//   final ValueChanged<String> onMonthChanged;

//   final String? selectedAccountValue;
//   final List<MonthAccountSelectorItem> accountItems;
//   final ValueChanged<String?> onAccountChanged;
//   final String allAccountsLabel;

//   const MonthAccountSelectorHeader({
//     super.key,
//     required this.months,
//     required this.currentMonth,
//     required this.onMonthChanged,
//     required this.selectedAccountValue,
//     required this.accountItems,
//     required this.onAccountChanged,
//     this.allAccountsLabel = '전체 계좌',
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (context.isMobile) {
//       return MobileMonthAccountSelectorHeader(
//         months: months,
//         currentMonth: currentMonth,
//         onMonthChanged: onMonthChanged,
//         selectedAccountValue: selectedAccountValue,
//         accountItems: accountItems,
//         onAccountChanged: onAccountChanged,
//         allAccountsLabel: allAccountsLabel,
//       );
//     }

//     return DesktopMonthAccountSelectorHeader(
//       months: months,
//       currentMonth: currentMonth,
//       onMonthChanged: onMonthChanged,
//       selectedAccountValue: selectedAccountValue,
//       accountItems: accountItems,
//       onAccountChanged: onAccountChanged,
//       allAccountsLabel: allAccountsLabel,
//     );
//   }
// }