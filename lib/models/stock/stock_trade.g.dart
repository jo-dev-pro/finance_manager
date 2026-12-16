// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_trade.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StockTrade _$StockTradeFromJson(Map<String, dynamic> json) => _StockTrade(
  id: json['id'] as String?,
  yearMonth: json['year_month'] as String,
  tradeDate: json['trade_date'] as String,
  accountId: json['account_id'] as String,
  stockItemId: json['stock_item_id'] as String,
  accountName: json['account_name'] as String?,
  stockItemName: json['stock_item_name'] as String?,
  type: $enumDecode(_$StockTradeTypeEnumMap, json['type']),
  quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
  unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
  adjustedUnitPrice: (json['adjusted_unit_price'] as num?)?.toDouble(),
  note: json['note'] as String?,
);

Map<String, dynamic> _$StockTradeToJson(_StockTrade instance) =>
    <String, dynamic>{
      'id': instance.id,
      'year_month': instance.yearMonth,
      'trade_date': instance.tradeDate,
      'account_id': instance.accountId,
      'stock_item_id': instance.stockItemId,
      'account_name': instance.accountName,
      'stock_item_name': instance.stockItemName,
      'type': _$StockTradeTypeEnumMap[instance.type]!,
      'quantity': instance.quantity,
      'unit_price': instance.unitPrice,
      'adjusted_unit_price': instance.adjustedUnitPrice,
      'note': instance.note,
    };

const _$StockTradeTypeEnumMap = {
  StockTradeType.buy: 'buy',
  StockTradeType.sell: 'sell',
};
