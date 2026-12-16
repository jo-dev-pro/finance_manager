import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock_trade.freezed.dart';
part 'stock_trade.g.dart';

enum StockTradeType {
  @JsonValue('buy')
  buy,
  @JsonValue('sell')
  sell,
}

@freezed
abstract class StockTrade with _$StockTrade {
  const StockTrade._();

  const factory StockTrade({
    String? id,
    @JsonKey(name: 'year_month') required String yearMonth, // 예: '2026-12' (월별 집계/필터용)
    @JsonKey(name: 'trade_date') required String tradeDate, // 거래일 (예: '2026-12-15')
    @JsonKey(name: 'account_id') required String accountId,
    @JsonKey(name: 'stock_item_id') required String stockItemId,
    @JsonKey(name: 'account_name') String? accountName,
    @JsonKey(name: 'stock_item_name') String? stockItemName,

    required StockTradeType type, // buy(매수) / sell(매도)
    @Default(0.0) double quantity, // 체결 수량 (소수점 지원)
    @JsonKey(name: 'unit_price') @Default(0.0) double unitPrice, // 체결 단가

    // 병합·감자·분할 등 이벤트 시 보정 단가/메모 관리용
    @JsonKey(name: 'adjusted_unit_price') double? adjustedUnitPrice,
    String? note, // 예: '1:5 병합 반영', '무상감자 반영'
  }) = _StockTrade;

  factory StockTrade.fromJson(Map<String, dynamic> json) =>
      _$StockTradeFromJson(json);

  // 실제 표시·계산에 쓸 유효 단가 (보정 단가가 있으면 우선 사용)
  double get effectiveUnitPrice => adjustedUnitPrice ?? unitPrice;

  // 거래 금액 (수량 * 유효 단가)
  double get amount => quantity * effectiveUnitPrice;
}
