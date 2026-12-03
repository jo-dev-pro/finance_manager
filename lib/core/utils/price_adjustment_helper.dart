import '../../../../models/monthly_data/monthly_stock_balance.dart';

class PriceAdjustmentHelper {
  PriceAdjustmentHelper._();

  static double getCumulativeFactor({
    required String stockItemId,
    required String targetYearMonth,
    required List<MonthlyStockBalance> allStockBalances,
    String? accountId,
  }) {
    final matching = allStockBalances
        .where(
          (b) =>
              b.stockItemId == stockItemId &&
              (accountId == null || b.accountId == accountId) &&
              b.yearMonth.compareTo(targetYearMonth) > 0 &&
              b.priceAdjustmentFactor > 0 &&
              b.priceAdjustmentFactor != 1.0,
        )
        .toList()
      ..sort((a, b) => a.yearMonth.compareTo(b.yearMonth));

    double multiplier = 1.0;
    for (final item in matching) {
      multiplier *= item.priceAdjustmentFactor;
    }
    return multiplier;
  }

  static ({double adjustedPrice, double adjustedBalance, double factor})
      resolveValuation({
    required MonthlyStockBalance item,
    required List<MonthlyStockBalance> allStockBalances,
  }) {
    final factor = getCumulativeFactor(
      stockItemId: item.stockItemId,
      targetYearMonth: item.yearMonth,
      allStockBalances: allStockBalances,
      accountId: item.accountId,
    );
    final adjustedPrice = item.currentPrice * factor;
    final adjustedBalance = item.quantity * adjustedPrice;
    return (
      adjustedPrice: adjustedPrice,
      adjustedBalance: adjustedBalance,
      factor: factor,
    );
  }
}