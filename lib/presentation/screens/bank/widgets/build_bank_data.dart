// import 'package:flutter/material.dart';

// import '../../../../core/utils/app_text_styles.dart';
// import '../../../../core/utils/number_formatter.dart';
// import '../../../../core/widgets/account_card.dart';
// import '../../../../core/widgets/section_title.dart';
// import '../../../../core/widgets/summary_card.dart';
// import '../../../../providers/bank/bank_provider.dart';

// class BuildBankData extends StatelessWidget {
//   final List<BankAccountItem> rawItems;

//   const BuildBankData({super.key, required this.rawItems});

//   @override
//   Widget build(BuildContext context) {
//     final items = rawItems.where((item) {
//       final type = item.account.accountType.toUpperCase();
//       return type == '은행';
//     }).toList();

//     final double totalCurrentBalance = items.fold(
//       0,
//       (sum, i) => sum + i.currentBalance,
//     );
//     final double totalDiffFromLastMonth = items.fold(
//       0,
//       (sum, i) => sum + i.diffFromLastMonth,
//     );

//     return SingleChildScrollView(
//       padding: const EdgeInsets.only(bottom: 20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SummaryCard(
//             title: '은행 자산',
//             mainAmountText: totalCurrentBalance.toWon(),
//             diffFromLastMonth: totalDiffFromLastMonth,
//           ),
//           const SizedBox(height: 12),
//           const SectionTitle('계좌 목록'),
//           if (items.isEmpty)
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 32),
//               child: Center(
//                 child: Text(
//                   '등록된 은행 계좌/자산 내역이 없습니다.',
//                   style: AppTextStyles.body(context, color: Colors.grey),
//                 ),
//               ),
//             )
//           else
//             ListView.separated(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: items.length,
//               separatorBuilder: (_, __) => const SizedBox(height: 8),
//               itemBuilder: (context, index) => _buildBankTile(items[index]),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBankTile(BankAccountItem item) {
//     final account = item.account;
//     final diff = item.diffFromLastMonth;
//     final logoUrl = account.logoUrl;
//     final institutionText = account.accountNumber ?? '';

//     return AccountCard(
//       logoUrl: logoUrl,
//       institution: institutionText,
//       accountName: item.productName,
//       totalBalance: item.currentBalance,
//       diffFromLastMonth: diff,
//     );
//   }
// }