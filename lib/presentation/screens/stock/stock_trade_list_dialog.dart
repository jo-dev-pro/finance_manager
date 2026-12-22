// import 'package:collection/collection.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../../core/utils/app_text_styles.dart';
// import '../../../../core/utils/number_formatter.dart';
// import '../../../../core/utils/responsive_extension.dart';
// import '../../../../core/widgets/app_snackbar.dart';
// import '../../../../core/widgets/desktop/desktop_app_dialog.dart';
// import '../../../../core/widgets/jtext.dart';
// import '../../../../core/widgets/mobile/mobile_app_dialog.dart';
// import '../../../../models/stock/stock_trade.dart';
// import '../../../../providers/account/account_provider.dart';
// import '../../../../providers/stock/stock_item_provider.dart';
// import '../../../../providers/stock/stock_trade_provider.dart';
// import 'widgets/stock_trade_dialog.dart';

// class StockTradeListDialog extends ConsumerStatefulWidget {
//   final String? initialYearMonth;
//   final String? initialAccountId;
//   final String? initialStockItemId;

//   const StockTradeListDialog({
//     super.key,
//     this.initialYearMonth,
//     this.initialAccountId,
//     this.initialStockItemId,
//   });

//   @override
//   ConsumerState<StockTradeListDialog> createState() =>
//       _StockTradeListDialogState();
// }

// class _StockTradeListDialogState extends ConsumerState<StockTradeListDialog> {
//   late String _selectedMonthFilter; // 'all' 또는 'YYYY-MM'
//   String? _selectedAccountFilter; // null이면 전체
//   String? _selectedStockFilter; // null이면 전체

//   @override
//   void initState() {
//     super.initState();
//     _selectedMonthFilter = widget.initialYearMonth ?? 'all';
//     _selectedAccountFilter = widget.initialAccountId;
//     _selectedStockFilter = widget.initialStockItemId;
//   }

//   void _openTradeEditor({
//     StockTrade? editTrade,
//     String? yearMonth,
//     String? accountId,
//     String? stockItemId,
//   }) {
//     final child = StockTradeDialog(
//       initialYearMonth: yearMonth ??
//           (_selectedMonthFilter == 'all' ? null : _selectedMonthFilter),
//       initialAccountId: accountId ?? _selectedAccountFilter,
//       initialStockItemId: stockItemId ?? _selectedStockFilter,
//       editTrade: editTrade,
//     );

//     if (context.isMobile) {
//       showModalBottomSheet(
//         context: context,
//         isScrollControlled: true,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         builder: (_) => child,
//       );
//       return;
//     }

//     showDialog(
//       context: context,
//       builder: (_) => Dialog(
//         backgroundColor: Colors.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//           side: BorderSide(color: Colors.indigo.shade100),
//         ),
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 520),
//           child: child,
//         ),
//       ),
//     );
//   }

//   void _confirmDeleteTrade(StockTrade trade) {
//     if (trade.id == null) return;

//     final typeLabel = trade.type == StockTradeType.buy ? '매수' : '매도';
//     final stockLabel = trade.stockItemName ?? '종목';
//     final contentText =
//         '${trade.tradeDate} $stockLabel $typeLabel 내역을 삭제하시겠습니까?';

//     Future<void> deleteAction() async {
//       try {
//         await ref
//             .read(stockTradeProvider.notifier)
//             .deleteStockTrade(trade.id!);
//         if (!mounted) return;
//         AppSnackBar.showInfo(context, '매수·매도 내역이 삭제되었습니다.');
//       } catch (e) {
//         if (!mounted) return;
//         AppSnackBar.showError(context, '삭제 실패: $e');
//       }
//     }

//     if (context.isMobile) {
//       MobileAppDialog.showDeleteConfirm(
//         context,
//         title: '삭제 확인',
//         content: contentText,
//         onDelete: deleteAction,
//       );
//       return;
//     }

//     DesktopAppDialog.showDeleteConfirm(
//       context,
//       title: '삭제 확인',
//       content: contentText,
//       onDelete: deleteAction,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final tradesAsync = ref.watch(stockTradeProvider);
//     final accountsAsync = ref.watch(accountProvider);
//     final stockItemsAsync = ref.watch(stockItemProvider);

//     final accounts = accountsAsync.value ?? [];
//     final stockItems = stockItemsAsync.value ?? [];
//     final accountMap = {for (final a in accounts) a.id!: a};

//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.fromLTRB(20, 20, 20, context.bottomInset + 20),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 상단 헤더
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 '매수·매도 단가 내역',
//                 style: AppTextStyles.titleMedium(
//                   context,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextButton.icon(
//                     onPressed: () => _openTradeEditor(),
//                     icon: const Icon(Icons.add, size: 18),
//                     label: const Text('추가'),
//                     style: TextButton.styleFrom(
//                       foregroundColor: Colors.indigo.shade700,
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.close),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const Divider(),
//           const SizedBox(height: 8),

//           // 데이터 로딩 & 필터·리스트
//           Flexible(
//             child: tradesAsync.when(
//               loading: () => const Padding(
//                 padding: EdgeInsets.symmetric(vertical: 32),
//                 child: Center(child: CircularProgressIndicator()),
//               ),
//               error: (err, _) => Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 20),
//                 child: Text(
//                   '거래 내역 로딩 실패: $err',
//                   style: AppTextStyles.body(context, color: Colors.red.shade600),
//                 ),
//               ),
//               data: (allTrades) {
//                 final monthOptions = <String>{
//                   'all',
//                   if (widget.initialYearMonth != null)
//                     widget.initialYearMonth!,
//                   ...allTrades.map((t) => t.yearMonth),
//                 }.toList()
//                   ..sort((a, b) {
//                     if (a == 'all') return -1;
//                     if (b == 'all') return 1;
//                     return b.compareTo(a);
//                   });

//                 final validMonthFilter = monthOptions.contains(_selectedMonthFilter)
//                     ? _selectedMonthFilter
//                     : 'all';

//                 final filteredTrades = allTrades.where((t) {
//                   if (validMonthFilter != 'all' &&
//                       t.yearMonth != validMonthFilter) {
//                     return false;
//                   }
//                   if (_selectedAccountFilter != null &&
//                       _selectedAccountFilter!.isNotEmpty &&
//                       t.accountId != _selectedAccountFilter) {
//                     return false;
//                   }
//                   if (_selectedStockFilter != null &&
//                       _selectedStockFilter!.isNotEmpty &&
//                       t.stockItemId != _selectedStockFilter) {
//                     return false;
//                   }
//                   return true;
//                 }).toList();

//                 return Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // 필터 바 (월 / 종목)
//                     Row(
//                       children: [
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             initialValue: validMonthFilter,
//                             decoration: const InputDecoration(
//                               labelText: '기준월',
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                               contentPadding: EdgeInsets.symmetric(
//                                 horizontal: 10,
//                                 vertical: 10,
//                               ),
//                             ),
//                             items: monthOptions
//                                 .map(
//                                   (m) => DropdownMenuItem(
//                                     value: m,
//                                     child: Text(
//                                       m == 'all' ? '전체 월' : m,
//                                       style: AppTextStyles.body(context),
//                                     ),
//                                   ),
//                                 )
//                                 .toList(),
//                             onChanged: (val) {
//                               if (val == null) return;
//                               setState(() => _selectedMonthFilter = val);
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: DropdownButtonFormField<String?>(
//                             initialValue: _selectedStockFilter,
//                             decoration: const InputDecoration(
//                               labelText: '종목',
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                               contentPadding: EdgeInsets.symmetric(
//                                 horizontal: 10,
//                                 vertical: 10,
//                               ),
//                             ),
//                             items: [
//                               DropdownMenuItem<String?>(
//                                 value: null,
//                                 child: Text(
//                                   '전체 종목',
//                                   style: AppTextStyles.body(context),
//                                 ),
//                               ),
//                               ...stockItems.map(
//                                 (s) => DropdownMenuItem<String?>(
//                                   value: s.id,
//                                   child: Text(
//                                     '${s.itemName} (${s.stockCode})',
//                                     style: AppTextStyles.body(context),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                             onChanged: (val) {
//                               setState(() => _selectedStockFilter = val);
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),

//                     // 목록
//                     if (filteredTrades.isEmpty)
//                       Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 28),
//                         child: Text(
//                           '등록된 매수·매도 내역이 없습니다.',
//                           style: AppTextStyles.body(
//                             context,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       )
//                     else
//                       Flexible(
//                         child: ListView.separated(
//                           shrinkWrap: true,
//                           itemCount: filteredTrades.length,
//                           separatorBuilder: (_, __) =>
//                               const SizedBox(height: 8),
//                           itemBuilder: (context, index) {
//                             final trade = filteredTrades[index];
//                             final matchedAcc =
//                                 accountMap[trade.accountId] ??
//                                 accounts.firstWhereOrNull(
//                                   (a) => a.id == trade.accountId,
//                                 );
//                             final isForeign =
//                                 matchedAcc?.isForeignCurrency ?? false;
//                             final isBuy = trade.type == StockTradeType.buy;
//                             final hasAdjustedPrice =
//                                 trade.adjustedUnitPrice != null &&
//                                     trade.adjustedUnitPrice! > 0;

//                             String formatPrice(double val) =>
//                                 isForeign ? val.toUSD() : val.toWon();

//                             return Card(
//                               elevation: 0,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 side: BorderSide(
//                                   color: Colors.indigo.shade100,
//                                 ),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Row(
//                                           children: [
//                                             Container(
//                                               padding:
//                                                   const EdgeInsets.symmetric(
//                                                 horizontal: 8,
//                                                 vertical: 2,
//                                               ),
//                                               decoration: BoxDecoration(
//                                                 color: isBuy
//                                                     ? Colors.red.shade50
//                                                     : Colors.blue.shade50,
//                                                 borderRadius:
//                                                     BorderRadius.circular(6),
//                                               ),
//                                               child: Text(
//                                                 isBuy ? '매수' : '매도',
//                                                 style: AppTextStyles.caption(
//                                                   context,
//                                                   color: isBuy
//                                                       ? Colors.red.shade700
//                                                       : Colors.blue.shade700,
//                                                   fontWeight: FontWeight.bold,
//                                                 ),
//                                               ),
//                                             ),
//                                             const SizedBox(width: 8),
//                                             Text(
//                                               trade.tradeDate,
//                                               style: AppTextStyles.caption(
//                                                 context,
//                                                 color: Colors.grey.shade700,
//                                                 fontWeight: FontWeight.w600,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Row(
//                                           mainAxisSize: MainAxisSize.min,
//                                           children: [
//                                             IconButton(
//                                               icon: const Icon(
//                                                 Icons.edit_outlined,
//                                                 size: 18,
//                                               ),
//                                               tooltip: '수정',
//                                               visualDensity:
//                                                   VisualDensity.compact,
//                                               onPressed: () => _openTradeEditor(
//                                                 editTrade: trade,
//                                               ),
//                                             ),
//                                             IconButton(
//                                               icon: Icon(
//                                                 Icons.delete_outline,
//                                                 size: 18,
//                                                 color: Colors.red.shade600,
//                                               ),
//                                               tooltip: '삭제',
//                                               visualDensity:
//                                                   VisualDensity.compact,
//                                               onPressed: () =>
//                                                   _confirmDeleteTrade(trade),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       trade.stockItemName ?? '알 수 없는 종목',
//                                       style: AppTextStyles.body(
//                                         context,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     if (trade.accountName != null &&
//                                         trade.accountName!.isNotEmpty) ...[
//                                       const SizedBox(height: 2),
//                                       Text(
//                                         trade.accountName!,
//                                         style: AppTextStyles.caption(
//                                           context,
//                                           color: Colors.grey.shade600,
//                                         ),
//                                       ),
//                                     ],
//                                     const SizedBox(height: 6),
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         JText(
//                                           '수량: ${trade.quantity.toCommaString()}주 · 단가: ${formatPrice(trade.effectiveUnitPrice)}',
//                                           role: JTextRole.caption,
//                                           style: AppTextStyles.caption(
//                                             context,
//                                             color: Colors.grey.shade800,
//                                           ),
//                                         ),
//                                         JText(
//                                           formatPrice(trade.amount),
//                                           role: JTextRole.number,
//                                           style: AppTextStyles.number(
//                                             context,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.indigo.shade800,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     if (hasAdjustedPrice) ...[
//                                       const SizedBox(height: 2),
//                                       Text(
//                                         '원래 단가: ${formatPrice(trade.unitPrice)} → 보정 단가 적용됨',
//                                         style: AppTextStyles.caption(
//                                           context,
//                                           color: Colors.indigo.shade700,
//                                         ),
//                                       ),
//                                     ],
//                                     if (trade.note != null &&
//                                         trade.note!.isNotEmpty) ...[
//                                       const SizedBox(height: 2),
//                                       Text(
//                                         '메모: ${trade.note}',
//                                         style: AppTextStyles.caption(
//                                           context,
//                                           color: Colors.grey.shade600,
//                                         ),
//                                       ),
//                                     ],
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
