import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/monthly_data/monthly_stock_balance_provider.dart';


/// 2026-06 이후 주식월말DB 기준 종목별 월별 종가(currentPrice)를 콘솔에 출력
Future<void> printMonthlyClosePricesFromJune2026(WidgetRef ref) async {
  const startYearMonth = '2026-03';

print('print');

  final items = await ref.read(allMonthlyStockBalancesProvider.future);

  // 2026-06 이후 데이터 필터링 ('YYYY-MM' 기준)
  final filtered = items
      .where((item) => item.balanceItem.yearMonth.compareTo(startYearMonth) >= 0)
      .toList();

  if (filtered.isEmpty) {
    debugPrint('[$startYearMonth 이후] 조회된 주식 월말 데이터가 없습니다.');
    return;
  }

  final months = filtered
      .map((e) => e.balanceItem.yearMonth)
      .toSet()
      .toList()
    ..sort();

  // 종목 키 -> { 'YYYY-MM': currentPrice }
  final Map<String, Map<String, double>> byStock = {};

  for (final item in filtered) {
    final balance = item.balanceItem;
    final code = item.stockItem?.stockCode.trim();
    final name = item.stockItem?.itemName.trim().isNotEmpty == true
        ? item.stockItem!.itemName.trim()
        : (balance.stockItemName?.trim().isNotEmpty == true
            ? balance.stockItemName!.trim()
            : balance.stockItemId);

    final stockKey = (code != null && code.isNotEmpty) ? '$code ($name)' : name;

    byStock.putIfAbsent(stockKey, () => {});
    // currentPrice는 non-nullable double (기본값 0.0)
    if (balance.currentPrice > 0 || !byStock[stockKey]!.containsKey(balance.yearMonth)) {
      byStock[stockKey]![balance.yearMonth] = balance.currentPrice;
    }
  }

  final sortedStockKeys = byStock.keys.toList()..sort();
  final intFmt = NumberFormat('#,##0');
  final decFmt = NumberFormat('#,##0.##');

  String formatPrice(double? price) {
    if (price == null) return '-';
    if (price == 0) return '0';
    return price % 1 == 0 ? intFmt.format(price) : decFmt.format(price);
  }

  final header = ['종목', ...months].join(' | ');
  final divider = List.filled(months.length + 1, '---').join(' | ');

  debugPrint('=== 주식월말DB 종목별 월별 종가 ($startYearMonth 이후) ===');
  debugPrint('| $header |');
  debugPrint('| $divider |');

  for (final stockKey in sortedStockKeys) {
    final rowCells = months
        .map((ym) => formatPrice(byStock[stockKey]?[ym]))
        .join(' | ');
    debugPrint('| $stockKey | $rowCells |');
  }
}